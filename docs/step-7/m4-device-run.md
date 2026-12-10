# Device line of the gate of M4: Genymotion Cloud, Android 16, 2026-12-10 (UTC)

## Results to read first
- **Every phase of `integration_test/cell_notification_test.dart` exited 0 on e6d13c5.** That covers without-permission, start, after-restart, soon and observe. The checklist files generated again are identical to `assets/checklists/`.
- **The alarm did NOT come back after the reboot, before any launch.** `dumpsys alarm` showed the reminder's alarm before the reboot (RTC_WAKEUP, origWhen 2027-11-10 09:00). It did not show it 60 s after `sys.boot_completed`, nor about 3 min after the boot. Both times it had 0 lines for the package.
  - After the boot, `dumpsys package` shows `stopped=true`, so the boot receiver was never started: `pidof` was empty and logcat has no "Start proc ... for broadcast" for the package.
  - The 2026-12-09 run (trip-device-run.md, point 7) showed the opposite: the alarm survived.
  - In this run, the phase after-restart found key 1 pending before the application started. That came from the plugin's stored list (`scheduled_notifications.xml` still held `"id":1`), not from an alarm at the system.
- **After the reboot the device was locked.** The phase after-restart waited behind the lock screen for about 9.5 min. Its 60 s waits did not fail. It finished once I ran `wm dismiss-keyguard` and `svc power stayon true` again (12:50:05Z). Those two settings are lost by `adb reboot`.
- Nothing was corrected. The instance is stopped and was verified gone. `git status --short` is empty at the start and at the end.

## Checkout
- `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d`
- `git rev-parse HEAD` gives e6d13c5340367fe7038164e775f95fcc697ac0bc (short: e6d13c5).
- `git status --short` gave no output before and after.
- Builds wrote only to git-ignored paths (`build/`). They created no untracked path.

## Device
- **Recipe:** `dba512d7-021a-4f18-8fe5-38d4548dbcfb`.
- **Instance:** `gate-m4-device`, UUID `55476fe0-0b11-49ea-8ce2-dcbc0b9f700f`. It was started at 12:33:38Z with `--max-run-duration 90`.
- **Android version:** `ro.build.version.release` is 16 and the SDK is 36. The zone is GMT.
- **Serials:** `localhost:33917` before the reboot and `localhost:43339` after it, both from `gmsaas instances adbconnect`.
- **Prerequisites:** `gmsaas doctor` exited 0 ("Authentication OK", "Android SDK OK"). `adb` is `/home/arnaud/Android/Sdk/platform-tools/adb`.
- **Instance record:** `/tmp/claude-1000/s/999080772659/scratchpad/gate-m4-device/devices-started.txt`.

## Steps
`flutter` = `/home/arnaud/Local_Installs/flutter/bin/flutter test integration_test/cell_notification_test.dart -d <serial>`. Logs are in `/tmp/claude-1000/s/999080772659/scratchpad/gate-m4-device/`.

| # | Command | Exit | Verdict | Log |
|---|---|---|---|---|
| 1 | `python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen`, then `cmp` on app-texts.json, cell-types.json and sidewinder.json | 0; cmp 0, 0, 0 | pass, identical | 01-generate.log |
| – | `gmsaas instances start ... gate-m4-device --max-run-duration 90`, then `adbconnect` | 0, 0 | ONLINE, localhost:33917 | 04, 05 |
| – | `wm dismiss-keyguard`; `svc power stayon true` | 0; 0 | done | 06-prepare.log |
| 2 | `flutter ... --no-uninstall --dart-define=CELL_REMINDER_PHASE=without-permission` | 0 | pass | 07-without-permission.log |
| 3 | `pm grant ... POST_NOTIFICATIONS` (then `granted=true`), and `flutter ... --no-uninstall ...=start` | 0; 0 | pass | 08-grant.log, 09-start.log |
| 4a | `monkey -p P -c android.intent.category.LAUNCHER 1`, 5 s, `input keyevent KEYCODE_HOME`, `dumpsys alarm` | 0, 0, 0 | alarm present | 10, 11-alarm-before-reboot-full.log |
| 4b | `run-as P cat shared_prefs/scheduled_notifications.xml` | 0 | holds `"id":1` | 12-scheduled-prefs.log |
| 4c | `adb reboot` (12:36:21Z), then `gmsaas instances adbconnect` | 0; 0 (localhost:43339) | done | 13, 14 |
| 4d | wait for `sys.boot_completed`=1 (12:36:50Z), 60 s more, `dumpsys alarm` before any launch | 0 | **alarm ABSENT** | 15, 16-alarm-after-reboot-full.log |
| 4e | `dumpsys package P` and a second `dumpsys alarm` at 12:39:44Z, still before any launch | 0 | `stopped=true`, alarm absent | 17, 18 |
| 5 | `flutter ... --no-uninstall ...=after-restart` | 0 (took 9 min 35 s) | pass | 19-after-restart.log, 20, 21 |
| 6 | `flutter ... --no-uninstall ...=soon` | 0 | pass | 22-soon.log |
| 7 | `flutter ... ...=observe` (last, which uninstalls) | 0 | pass (asserts nothing) | 23-observe.log |
| 8 | `gmsaas instances stop 55476fe0-...`, then `instances list` | 0 | gone | 24, 25 |

## "CELL REMINDER GATE:" lines
Each line was printed twice in its log; the duplicates are removed here.
- **without-permission:**
  - `CELL REMINDER GATE: phase without-permission, before the start: pending [], active []`
  - `CELL REMINDER GATE: phase without-permission, key null, row state null, day null 09:00 in zone GMT, epoch ms null, permitted false, report CellReminderReport(permitted: false, scheduled: 0, shownAtOnce: 0, markedShown: 0, cancelled: 0, waitingForPermission: 1), active []`
- **start:**
  - `CELL REMINDER GATE: phase start, before the start: pending [], active []`
  - `CELL REMINDER GATE: phase start, key 1, row state scheduled, day 2027-11-10 09:00 in zone GMT, epoch ms 1825837200000, permitted true, report CellReminderReport(permitted: true, scheduled: 1, shownAtOnce: 0, markedShown: 0, cancelled: 0, waitingForPermission: 0), active []`
- **after-restart:**
  - `CELL REMINDER GATE: phase after-restart, before the start: pending [1], active []`
  - `CELL REMINDER GATE: phase after-restart, key 1, row state scheduled, day 2027-11-10 09:00 in zone GMT, epoch ms 1825837200000, permitted true, report CellReminderReport(permitted: true, scheduled: 1, shownAtOnce: 0, markedShown: 0, cancelled: 0, waitingForPermission: 0), active []`
  - `CELL REMINDER GATE: phase after-restart, unit deleted, key 1 pending false`
- **soon:**
  - `CELL REMINDER GATE: phase soon, before the start: pending [], active []`
  - `CELL REMINDER GATE: phase soon, key 3, row state scheduled, day 2026-12-11 09:00 in zone GMT, epoch ms 1796979600000, permitted true, report CellReminderReport(permitted: true, scheduled: 2, shownAtOnce: 0, markedShown: 0, cancelled: 0, waitingForPermission: 0), active []`
- **observe:**
  - `CELL REMINDER GATE: phase observe, before the start: pending [2, 3], active []`
  - `CELL REMINDER GATE: phase observe, key 3, row state scheduled, day 2026-12-11 09:00 in zone GMT, epoch ms 1796979600000, permitted true, report CellReminderReport(permitted: true, scheduled: 2, shownAtOnce: 0, markedShown: 0, cancelled: 0, waitingForPermission: 0), active []`
- **Key 2:** "soon" and "observe" report `scheduled: 2`, and observe lists key 2 as pending. The 2026-12-09 run shows the same thing. I did not look into which row key 2 belongs to.

## Alarm before and after the reboot
**Before the reboot** (11-alarm-before-reboot-full.log, lines 351-353):
```
RTC_WAKEUP #39: Alarm{c3fa541 type 0 origWhen 1825837200000 whenElapsed 28931164422 io.github.arnauddupuis.universalccrchecklist}
  tag=*walarm*:io.github.arnauddupuis.universalccrchecklist/com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver
  type=RTC_WAKEUP origWhen=2027-11-10 09:00:00.000 window=+1h0m0s0ms repeatInterval=0 count=0 flags=0x20
```
- The uid of the application (u0a120) was in "Active uids", so the launch took place.
- I did not read the `stopped=` flag before the reboot.

**After the reboot, before any launch:**
- 15-after-boot.log at 12:37:51Z: uptime 81 s, `pidof` exit 1, and `dumpsys alarm` has no line for the package.
- 18-alarm-after-reboot-recheck.log at 12:39:44Z: uptime 195 s, `pidof` exit 1, 0 lines for the package, `stopped=true`.
- 17-after-boot-diagnosis.log, `dumpsys package`: `User 0: ... installed=true ... stopped=true notLaunched=false`, `RECEIVE_BOOT_COMPLETED: granted=true`, `POST_NOTIFICATIONS: granted=true`, and `ScheduledNotificationBootReceiver` is registered.
- In logcat after the boot, other apps' BootReceivers were started (`Start proc ... com.android.rkpdapp ... for broadcast`), but none of this package's.

**Why the package was stopped is not settled by what I saw.** One possible cause: the stopped flag was not yet saved when the reboot came. I did not time the launch; the reboot was at 12:36:21Z.

## What failed
1. **The alarm did not survive the restart in this run** (step 4, above). The test still passes because:
   - the pending list it reads before the start is the plugin's stored list;
   - the application schedules the reminder again when it starts.

   So this run does not show that a phone that restarts and is not opened keeps the reminder. The 2026-12-09 run did show it (trip-device-run.md, point 7).
2. **The phase after-restart blocked behind the lock screen.**
   - The reboot reset `dismiss-keyguard` and `stayon`. Logcat at 12:40:29: `... isSleeping=true ...`. Then `mCurrentFocus=Window{... NotificationShade}`, and the screenshot 20-after-restart-screen.png shows the lock screen.
   - The test's 60 s patience did not trip.
   - The phase ended "All tests passed!" at 09:35, after my `wm dismiss-keyguard` at 12:50:05Z.

**Recommended correction of the procedure (wave-4-map.md D.2, step 5):**
- After `adb reboot` and `adbconnect`, run `wm dismiss-keyguard` and `svc power stayon true` again.
- Before the reboot, check `dumpsys package P | grep stopped=false` and wait until it reads false.
- Then rerun steps 4 to 5, to tell a test-procedure artefact from a real loss of the alarm.

## Instance stopped
- Before the stop: `svc power stayon false`, exit 0.
- `gmsaas instances stop 55476fe0-0b11-49ea-8ce2-dcbc0b9f700f` gave exit 0.
- `gmsaas instances list` afterwards:
```
UUID                                  NAME             ADB SERIAL    STATE
------------------------------------  ---------------  ------------  --------
d2e32707-e1b8-4ed2-9606-9593fe0f6a9c  demo-android-16  0.0.0.0       RECYCLED
```
- demo-android-16 is not ours and was not touched.
- The observe phase ran without `--no-uninstall`, so the application was uninstalled at the end.

## Checkout at the end
`GIT_OPTIONAL_LOCKS=0 git status --short` gives no output. HEAD is still e6d13c5.

## Not run, and manual steps left
- `dumpsys notification` for the channel (D.2 step 8) was not run: it was not in this brief.
- The D.3 clock-moving sequences were not run.
- Left to do: rerun steps 4 to 5 with the corrections above.

The device line of the gate of M4 did not pass on e6d13c5: every phase of cell_notification_test exited 0 (pending under key 1 after the start and after the reboot), but the system alarm of the reminder was absent after the reboot until the application was launched (the package was `stopped=true`), so "pending after a restart" was shown only by the plugin's stored list; steps 4 to 5 need a rerun with the corrected procedure.

## Questions for Arnaud
none
