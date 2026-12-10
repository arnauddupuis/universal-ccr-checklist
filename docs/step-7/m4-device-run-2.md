# Device rerun of the gate of M4: does the cell reminder's alarm survive a restart before the application is opened? (Genymotion Cloud, Android 16, 2026-12-10 UTC)

## Results to read first
- **Test package: the alarm IS back after `adb reboot`, before any launch, with the same origWhen.** That is `origWhen 1825837200000` = 2027-11-10 09:00:00.000. After the reboot:
  - `stopped=false`.
  - The process ran (pid 4602).
  - Logcat has `Start proc 4602:... for broadcast {.../com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver}` at 13:24:39.588, so the boot receiver ran.
- **Release package 864f610 (the one he has): the alarm IS back after `adb reboot`, before any launch, with the same origWhen** (2027-11-10 09:00:00.000):
  - `stopped=false`, pid 4552, and the boot receiver started at 13:31:40.198.
  - It is also back after a second restart through `svc power reboot`: `stopped=false`, pid 4559, the boot receiver at 13:33:50.381, one alarm of the package, same origWhen.
- **Cause of the failure this morning: `flutter test` force-stops the package at its end, and that also cancels the alarm.**
  - Right after the start phase, `stopped=true`.
  - `dumpsys alarm` showed no live alarm of the package, only a recent-history entry `Reason=pi_cancelled ... rtc=2026-12-10 13:21:42.606` for the plugin's ScheduledNotificationReceiver. That is the moment the test run ended.
  - The launch through the launcher cleared the flag at once (`stopped=false` at the first poll, 0 s) and put the alarm back.
  - With two more minutes before the reboot, the boot receiver ran and the alarm came back. This fits the guess of the first run (the reboot came before the cleared flag was saved), but it does not prove it.
- **The stopped flag at each moment:**

| Moment | Package | stopped= |
|---|---|---|
| right after the `start` phase of `flutter test` | test | true |
| 0 s after the launcher launch (first poll) | test | false |
| 2 min later, before the reboot | test | false |
| 90 s after boot_completed, before any launch | test | false |
| just installed, never opened | release | true (`notLaunched=true`) |
| after use, before the reboot, and 2 min later | release | false |
| 90 s after boot_completed (adb reboot), before any launch | release | false |
| 90 s after boot_completed (svc power reboot), before any launch | release | false |

- Every phase of the test exited 0: without-permission, start, after-restart.
- Nothing was corrected. The instance is stopped and verified gone. `git status --short` was empty at the start and at the end.

## Checkout
- `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d`
- `git rev-parse HEAD` gives e6d13c5340367fe7038164e775f95fcc697ac0bc (short e6d13c5), as asked.
- `GIT_OPTIONAL_LOCKS=0 git status --short` gave no output before and after.
- The build of `flutter test` wrote only to git-ignored paths (`build/`, `.dart_tool/`). It created no untracked path.
- The release APK was read from the main checkout: `/home/arnaud/Code/universal-ccr-checklist/build/trip/universal-ccr-checklist-trip-864f610.apk`. Its sha256 is `e966f2a510bde7ca735885939dbeacd660f4029aa674f4880909ee760c79ea57`, the expected value.

## Device
- **Recipe:** `dba512d7-021a-4f18-8fe5-38d4548dbcfb`.
- **Instance:** `gate-m4-device-2`, UUID `630abeea-b047-4b33-964d-adac2810f85a`. It was started at 2026-12-10T13:19:50Z with `--max-run-duration 90`. `gmsaas instances get` gave ONLINE.
- **Android version:** `ro.build.version.release` is 16 and the SDK is 36. The zone (`persist.sys.timezone`) is GMT; `date` gave `Thu Dec 10 13:20:36 GMT 2026`.
- **Serials** (each from `gmsaas instances adbconnect`):

| When | Serial |
|---|---|
| at the start | localhost:39891 |
| after reboot 1 (adb reboot, test package) | localhost:44675 |
| after reboot 2 (adb reboot, release package) | localhost:35815 |
| after reboot 3 (svc power reboot, release package) | localhost:37967 |

- **Prerequisites:** `gmsaas doctor` exited 0 ("Authentication OK.", "Android SDK OK."). `adb` is `/home/arnaud/Android/Sdk/platform-tools/adb`.
- **Instance record:** `/tmp/claude-1000/s/999080772659/scratchpad/gate-m4-device-2/devices-started.txt`.
- After each reboot I ran `wm dismiss-keyguard` and `svc power stayon true` again. Each exited 0.
- Logs and pictures are in `/tmp/claude-1000/s/999080772659/scratchpad/gate-m4-device-2/` (S below).

## Steps
`flutter` = `/home/arnaud/Local_Installs/flutter/bin/flutter test integration_test/cell_notification_test.dart -d <serial> --no-uninstall --dart-define=CELL_REMINDER_PHASE=<phase>`. P = io.github.arnauddupuis.universalccrchecklist.

| # | Command | Exit | What it showed | Log |
|---|---|---|---|---|
| – | `gmsaas doctor`; `instances list`; `instances start ... gate-m4-device-2 --max-run-duration 90`; `adbconnect` | 0; 0; 0; 0 | ONLINE, localhost:39891 | 01, 02, 03, 04 |
| – | `wm dismiss-keyguard`; `svc power stayon true` | 0; 0 | Android 16 / SDK 36, GMT | 05-prepare.log |
| 1a | `flutter` phase without-permission | 0 | "All tests passed!" | 06-without-permission.log |
| 1b | `pm grant P android.permission.POST_NOTIFICATIONS` | 0 | `granted=true` | 07-grant.log |
| 1c | `flutter` phase start (ended 13:21:42) | 0 | "All tests passed!", key 1 scheduled | 08-start.log |
| 2 | `dumpsys package P \| grep -m1 stopped=` | 0 | **stopped=true**; the alarm was cancelled at 13:21:42.606 (`pi_cancelled`) | 09-stopped-after-test.log, 10 |
| 3a | `monkey -p P -c android.intent.category.LAUNCHER 1` (13:21:48); poll stopped=; 10 s; home | 0; –; 0 | stopped=false at the first poll (0 s) | 10-launch-poll.log |
| 3b | 2 min more (13:24:07), stopped=, `dumpsys alarm \| grep -B2 -A4 P` | 0 | stopped=false; alarm present, origWhen 2027-11-10 09:00 | 11-alarm-before-reboot.log (+ -full) |
| 4a | `adb reboot` (13:24:11), `adbconnect` | 0; 0 | localhost:44675 | 12-reboot.log |
| 4b | wait for sys.boot_completed (13:24:41); dismiss-keyguard; stayon; 90 s | 0; 0 | – | 13-boot.log |
| 4c | before any launch (13:26:13): stopped=, pidof, alarm, logcat grep | 0, 0, 0, 0 | **alarm PRESENT, same origWhen**; stopped=false; pid 4602; boot receiver started | 14-after-reboot.log (+ -full) |
| 5 | `flutter` phase after-restart | 0 | pending [1] before the start, "All tests passed!" | 15-after-restart.log |
| 6a | `adb uninstall P` | 0 | Success | 16-install-release.log |
| 6b | sha256sum of the APK; `adb install <apk>` | 0; 0 | expected sha; Success; stopped=true notLaunched=true; POST_NOTIFICATIONS granted=false | 16-install-release.log |
| 7 | launcher; Accept; Add a unit (Sidewinder, "Invented Rerun Unit"); Enter cell 1 (galvanic, installed 2026-12-10, no manufacture date); Save; "Allow notifications"; Android "ALLOW"; Back to home; home; launcher; home | all `input`/`monkey` 0 | POST_NOTIFICATIONS `granted=true, flags=[ USER_SET|...]` | pictures 20 to 34, 34-relaunch.log |
| 8 | `dumpsys alarm` filtered on P; stopped= (13:29:08); 2 min; the same again (13:31:08) | 0 | alarm present, origWhen 2027-11-10 09:00:00.000 GMT; stopped=false both times | 35-alarm-release-before-reboot.log |
| 9a | `adb reboot` (13:31:12), `adbconnect` | 0; 0 | localhost:35815 | 36-reboot2.log |
| 9b | wait for boot_completed (13:31:42); dismiss-keyguard; stayon; 90 s | 0 | – | 37-boot2.log |
| 9c | before any launch (13:33:14): stopped=, pidof, alarm, logcat grep | 0, 0, 0, 0 | **alarm PRESENT, same origWhen**; 1 alarm of P; stopped=false; pid 4552; boot receiver started | 38-after-reboot2.log (+ -full) |
| 10a | `adb shell svc power reboot` (13:33:21), `adbconnect` | 255 (adb lost the connection when the device went down); 0 | localhost:37967; uptime 27.29 s at boot_completed, `sys.boot.reason` = `reboot,`, so the device did restart | 39-reboot3-svc.log, 40-boot3.log |
| 10b | before any launch (13:35:30): stopped=, pidof, alarm, logcat grep | 0, 0, 0, 0 | **alarm PRESENT, same origWhen**; 1 alarm of P; stopped=false; pid 4559; boot receiver started | 41-after-reboot3.log (+ -full) |
| 11 | launcher (13:35:35); the disclaimer, Accept; home; the unit; `dumpsys alarm` (13:36:02) | 0 | unit and cell 1 kept; 1 alarm, same origWhen | 42, 43, 44 pictures, 45-alarm-after-open.log |
| 12 | `svc power stayon false`; `gmsaas instances stop 630abeea-...`; `instances list` | 0; 0; 0 | gone | 45, 46-stop.log, 47-list-after.log |

## "CELL REMINDER GATE:" lines (each printed twice; duplicates removed)
- **without-permission** (exit 0):
  - `CELL REMINDER GATE: phase without-permission, before the start: pending [], active []`
  - `CELL REMINDER GATE: phase without-permission, key null, row state null, day null 09:00 in zone GMT, epoch ms null, permitted false, report CellReminderReport(permitted: false, scheduled: 0, shownAtOnce: 0, markedShown: 0, cancelled: 0, waitingForPermission: 1), active []`
- **start** (exit 0):
  - `CELL REMINDER GATE: phase start, before the start: pending [], active []`
  - `CELL REMINDER GATE: phase start, key 1, row state scheduled, day 2027-11-10 09:00 in zone GMT, epoch ms 1825837200000, permitted true, report CellReminderReport(permitted: true, scheduled: 1, shownAtOnce: 0, markedShown: 0, cancelled: 0, waitingForPermission: 0), active []`
- **after-restart** (exit 0, 3 s; it was not blocked by the lock screen this time):
  - `CELL REMINDER GATE: phase after-restart, before the start: pending [1], active []`
  - `CELL REMINDER GATE: phase after-restart, key 1, row state scheduled, day 2027-11-10 09:00 in zone GMT, epoch ms 1825837200000, permitted true, report CellReminderReport(permitted: true, scheduled: 1, shownAtOnce: 0, markedShown: 0, cancelled: 0, waitingForPermission: 0), active []`
  - `CELL REMINDER GATE: phase after-restart, unit deleted, key 1 pending false`

## Quoted outputs

**Step 2: right after the start phase (13:21:42)**
```
    User 0: ceDataInode=1127472 deDataInode=1714330 installed=true hidden=false suspended=false distractionFlags=0 stopped=true notLaunched=false enabled=0 instant=false virtual=false quarantined=false
```
`dumpsys alarm | grep -B2 -A4 P` before the launch (13:21:48) had no live alarm of P. It had only the exemption list and this history entry:
```
      #1: Reason=pi_cancelled elapsed=-5s449ms rtc=2026-12-10 13:21:42.606
        Snapshot:
          type=RTC_WAKEUP tag=*walarm*:io.github.arnauddupuis.universalccrchecklist/com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver 
```

**Step 3: launch and poll**
```
monkey exit 0 at 13:21:48
0s stopped=false
home exit 0 at 13:21:58
    User 0: ... stopped=false notLaunched=false ...
```
Two minutes later (13:24:07):
```
    User 0: ceDataInode=1127472 deDataInode=1714330 installed=true hidden=false suspended=false distractionFlags=0 stopped=false notLaunched=false enabled=0 instant=false virtual=false quarantined=false
    RTC_WAKEUP #37: Alarm{67e5e71 type 0 origWhen 1825837200000 whenElapsed 28928391905 io.github.arnauddupuis.universalccrchecklist}
      tag=*walarm*:io.github.arnauddupuis.universalccrchecklist/com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver
      type=RTC_WAKEUP origWhen=2027-11-10 09:00:00.000 window=+1h0m0s0ms repeatInterval=0 count=0 flags=0x20
      policyWhenElapsed: requester=+334d19h35m51s654ms app_standby=-2m19s604ms device_idle=-- battery_saver=-1m9s83ms
      whenElapsed=+334d19h35m51s654ms maxWhenElapsed=+334d20h35m51s654ms
```

**Step 4: test package, after `adb reboot`, before any launch**
```
boot_completed=1 at 13:24:41
dismiss exit 0
stayon exit 0
at 13:26:13, uptime: 112.36 380.82
--- stopped:
    User 0: ceDataInode=1127472 deDataInode=1714330 installed=true hidden=false suspended=false distractionFlags=0 stopped=false notLaunched=false enabled=0 instant=false virtual=false quarantined=false
--- pidof:
4602
pidof exit 0
--- alarm:
    RTC_WAKEUP #35: Alarm{7e49157 type 0 origWhen 1825837200000 whenElapsed 28928139200 io.github.arnauddupuis.universalccrchecklist}
      tag=*walarm*:io.github.arnauddupuis.universalccrchecklist/com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver
      type=RTC_WAKEUP origWhen=2027-11-10 09:00:00.000 window=+1h0m0s0ms repeatInterval=0 count=0 flags=0x20
      policyWhenElapsed: requester=+334d19h33m46s181ms app_standby=-1m33s861ms device_idle=-- battery_saver=-13s907ms
      whenElapsed=+334d19h33m46s181ms maxWhenElapsed=+334d20h33m46s181ms
--- logcat:
12-10 13:24:39.588  2474  2518 I ActivityManager: Start proc 4602:io.github.arnauddupuis.universalccrchecklist/u0a120 for broadcast {io.github.arnauddupuis.universalccrchecklist/com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver}
logcat grep exit 0
```
The `-B2` context lines of other packages' alarms are left out here; they are in S/14-after-reboot.log.

**Step 6: release package installed, never opened**
```
Success
uninstall exit 0
e966f2a510bde7ca735885939dbeacd660f4029aa674f4880909ee760c79ea57  /home/arnaud/Code/universal-ccr-checklist/build/trip/universal-ccr-checklist-trip-864f610.apk
Performing Streamed Install
Success
install exit 0
    versionName=1.0.0
      android.permission.RECEIVE_BOOT_COMPLETED: granted=true
    User 0: ceDataInode=1127500 deDataInode=1714205 installed=true hidden=false suspended=false distractionFlags=0 stopped=true notLaunched=true enabled=0 instant=false virtual=false quarantined=false
        android.permission.POST_NOTIFICATIONS: granted=false, flags=[ USER_SENSITIVE_WHEN_GRANTED|USER_SENSITIVE_WHEN_DENIED]
```

**Step 7: as a diver uses it.** Every value typed is INVENTED: the unit name "Invented Rerun Unit" and the installation date 2026-12-10.
- The disclaimer showed at the first launch ("Accept"). The home said "No unit yet.".
- Add a unit: "Sidewinder" (the only model, chosen), "3 cells", "Create the unit".
- **The notice for the notifications was NOT on the unit screen before a cell was entered** (picture 24-unit.png). It showed after cell 1 was saved (dump 29-unit-after-cell): "The application can notify you when a cell nears one of its age limits, if the phone allows its notifications; without them, the warnings stay on the home scre[en…]", then "Allow notifications" and "Not now".
  - So the cell was entered first and "Allow notifications" touched after.
  - Android's dialog said "Allow CCR Checklist to send you notifications?". I answered "ALLOW", which gave `POST_NOTIFICATIONS: granted=true, flags=[ USER_SET|...]`.
  - No `pm grant` was needed for the release package.
- One misstep with no effect: while filling the cell, a back key opened "Leave without saving?" and I chose "Back to the form". Nothing was lost: the form kept "Galvanic cell", and the date was typed after.
- Alarm right after "ALLOW" (13:28:39): present, origWhen 2027-11-10 09:00:00.000 (S/32-alarm-after-allow.log).
- Back to the home, home key (13:28:48), launcher (13:28:52), home (13:29:03). The process was still alive, so this second opening was a return to the running application and not a cold start.
- Pictures:
  - S/28-cell1-filled.png: "New cell", "Unit: Invented Rerun Unit", Position 1, "Galvanic cell" chosen, manufacture date empty, installation "2026-12-10".
  - S/31-unit-after-allow.png: the unit after "Allow": "Cell 1 · Galvanic cell / Manufacture date not entered / Installed 2026-12-10", the blue Info "Its manufacture date is missing…", "Change cell 1"; the notice is gone.
  - S/33-home-with-unit.png: the home with the unit card.

**Step 8: release package, before the reboot.** The device zone is GMT, and `date` gave `Thu Dec 10 13:29:08 GMT 2026`. origWhen 1825837200000 is **2027-11-10 09:00:00 GMT**.
```
    RTC_WAKEUP #35: Alarm{29e9dd4 type 0 origWhen 1825837200000 whenElapsed 28928139200 io.github.arnauddupuis.universalccrchecklist}
      tag=*walarm*:io.github.arnauddupuis.universalccrchecklist/com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver
      type=RTC_WAKEUP origWhen=2027-11-10 09:00:00.000 window=+1h0m0s0ms repeatInterval=0 count=0 flags=0x20
      policyWhenElapsed: requester=+334d19h30m51s645ms app_standby=-16s146ms device_idle=-- battery_saver=-16s146ms
      whenElapsed=+334d19h30m51s645ms maxWhenElapsed=+334d20h30m51s645ms
    User 0: ceDataInode=1127500 deDataInode=1714205 installed=true hidden=false suspended=false distractionFlags=0 stopped=false notLaunched=false enabled=0 instant=false virtual=false quarantined=false
after 2 min, at 13:31:08
    User 0: ... stopped=false notLaunched=false ...
    RTC_WAKEUP #34: Alarm{29e9dd4 type 0 origWhen 1825837200000 whenElapsed 28928139200 io.github.arnauddupuis.universalccrchecklist}
      type=RTC_WAKEUP origWhen=2027-11-10 09:00:00.000 ...
```
I did not try `run-as`, as asked.

**Step 9: release package, after `adb reboot`, before any launch**
```
boot_completed=1 at 13:31:42
dismiss exit 0
stayon exit 0
at 13:33:14, uptime: 112.98 383.41
--- stopped:
    User 0: ceDataInode=1127500 deDataInode=1714205 installed=true hidden=false suspended=false distractionFlags=0 stopped=false notLaunched=false enabled=0 instant=false virtual=false quarantined=false
--- pidof:
4552
pidof exit 0
--- alarm:
    RTC_WAKEUP #34: Alarm{dcc1dd3 type 0 origWhen 1825837200000 whenElapsed 28927718704 io.github.arnauddupuis.universalccrchecklist}
      tag=*walarm*:io.github.arnauddupuis.universalccrchecklist/com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver
      type=RTC_WAKEUP origWhen=2027-11-10 09:00:00.000 window=+1h0m0s0ms repeatInterval=0 count=0 flags=0x20
      policyWhenElapsed: requester=+334d19h26m45s224ms app_standby=-1m34s503ms device_idle=-- battery_saver=-14s515ms
      whenElapsed=+334d19h26m45s224ms maxWhenElapsed=+334d20h26m45s224ms
alarms of P: 1
--- logcat:
12-10 13:31:40.198  2460  2512 I ActivityManager: Start proc 4552:io.github.arnauddupuis.universalccrchecklist/u0a121 for broadcast {io.github.arnauddupuis.universalccrchecklist/com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver}
logcat grep exit 0
```

**Step 10: second restart with `svc power reboot`.** I used it because it is not the same command underneath. Its help says "svc power reboot [reason] — Perform a runtime shutdown and reboot device with specified reason": it goes through Android's power manager, while `adb reboot` is done by adbd. I did not check whether it is the same path as the Restart of the power menu, so it is only the nearest that adb offers.
```
svc power reboot exit 255        (adb lost the connection as the device went down)
boot_completed=1 at 13:33:59
uptime 27.29 53.27
boot reason: reboot, / reboot,
at 13:35:30, uptime: 119.01 408.73
--- stopped:
    User 0: ceDataInode=1127500 deDataInode=1714205 installed=true hidden=false suspended=false distractionFlags=0 stopped=false notLaunched=false enabled=0 instant=false virtual=false quarantined=false
--- pidof:
4559
pidof exit 0
--- alarm:
    RTC_WAKEUP #34: Alarm{676f258 type 0 origWhen 1825837200000 whenElapsed 28927588185 io.github.arnauddupuis.universalccrchecklist}
      tag=*walarm*:io.github.arnauddupuis.universalccrchecklist/com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver
      type=RTC_WAKEUP origWhen=2027-11-10 09:00:00.000 window=+1h0m0s0ms repeatInterval=0 count=0 flags=0x20
      policyWhenElapsed: requester=+334d19h24m28s717ms app_standby=-1m40s715ms device_idle=-- battery_saver=-20s750ms
      whenElapsed=+334d19h24m28s717ms maxWhenElapsed=+334d20h24m28s717ms
alarms of P: 1
--- logcat:
12-10 13:33:50.381  2472  2513 I ActivityManager: Start proc 4559:io.github.arnauddupuis.universalccrchecklist/u0a121 for broadcast {io.github.arnauddupuis.universalccrchecklist/com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver}
logcat grep exit 0
```

**Step 11: the application opened after the restarts (13:35:35)**
- The disclaimer showed again ("Do not show anymore" was never ticked). I touched "Accept".
- The home showed the unit card "Invented Rerun Unit / Sidewinder / Default unit / … / Cell 1 · Galvanic cell / Info: …".
- The unit (picture S/44-unit-after-reboots.png) showed "Invented Rerun Unit", "Sidewinder", "3 cells", the Draft notice, and "Cell 1 · Galvanic cell / Manufacture date not entered / Installed 2026-12-10" with the blue Info and "Change the cell". Cells 2 and 3 are "not entered". **The unit and its cell are kept.**
- Alarm at 13:36:02:
```
    RTC_WAKEUP #34: Alarm{c9d9d73 type 0 origWhen 1825837200000 whenElapsed 28927588186 io.github.arnauddupuis.universalccrchecklist}
      tag=*walarm*:io.github.arnauddupuis.universalccrchecklist/com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver
      type=RTC_WAKEUP origWhen=2027-11-10 09:00:00.000 window=+1h0m0s0ms repeatInterval=0 count=0 flags=0x20
alarms of P: 1
```

## What I could not do, and what differed from the brief
- **The notice "Allow notifications" was not on the unit screen until a cell was entered.** So in step 7 the cell was entered before the touch on "Allow notifications". This is what the application shows; I report it and judge nothing.
- **The second opening from the launcher in step 7 resumed the running process; it was not a cold start.** The alarm was already present before it (13:28:39, right after "ALLOW").
- **`svc power reboot` exited 255** because the device went down under adb. The uptime of 27 s at boot_completed and `sys.boot.reason=reboot,` show that it restarted.
- **I read no data files of the release package** (`run-as` was not used, as asked).
- **Nothing for `dumpsys notification`**: the reminder is due in 2027, so no notification was due during the run.
- **The release package was left installed on the instance**, which is now stopped and gone.

## Instance stopped
- Before the stop: `svc power stayon false`, exit 0.
- `gmsaas instances stop 630abeea-b047-4b33-964d-adac2810f85a` gave exit 0 (13:36:04Z).
- `gmsaas instances list` afterwards:
```
UUID                                  NAME             ADB SERIAL    STATE
------------------------------------  ---------------  ------------  --------
d2e32707-e1b8-4ed2-9606-9593fe0f6a9c  demo-android-16  0.0.0.0       RECYCLED
```
- gate-m4-device-2 is no longer listed. demo-android-16 is not ours and was not touched.

## Checkout at the end
`GIT_OPTIONAL_LOCKS=0 git status --short` gives no output. HEAD is still e6d13c5340367fe7038164e775f95fcc697ac0bc.

## Files
- Logs and pictures: `/tmp/claude-1000/s/999080772659/scratchpad/gate-m4-device-2/` (helpers shot.sh, t.sh, ui.py, find.py copied there; dumps in `dumps/`).
- Key pictures: `28-cell1-filled.png`, `31-unit-after-allow.png`, `33-home-with-unit.png`, `44-unit-after-reboots.png`.

After a restart of the device the alarm of the reminder is back before the application is opened, test package (with 2 min between the launch and the reboot): yes
After a restart of the device the alarm of the reminder is back before the application is opened, release package 864f610: yes

## Questions for Arnaud
none
