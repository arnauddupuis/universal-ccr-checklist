# K14 verify: the corrected package on Android 16 (package ffbd3da)

Every value I typed in the application is INVENTED: the unit names, the cells, the dates and the location. This device has no vibrator and no sound I can hear, so every verdict comes from Android's own records: `dumpsys notification --noredact`, `vibrator_manager`, `audio`, `alarm` and logcat, plus the shade.

## Results to read first

**SAID FIRST: an end of a timer can come 4.3 to 4.6 s late.** It still alerts; it is not silenced.
- **When:** the diver brings the application to the front 0.6 to 1.0 s before a timer ends. It happened all 3 times I hit that window (V6a-1, V6a-6, V6a-7). It did not happen at 1.07 s before (V6a-2), or from the moment of the end onwards.
- **What Android recorded:**
  - The application cancelled both pending alarms, the child and the summary, 0.16 to 0.21 s after it came to the front. `dumpsys alarm` "Removal history" shows `Reason=alarm_cancelled` at 21:13:30.239/.243, 21:19:45.549/.552 and 21:21:07.449/.455.
  - The alarms were then set again. In V6a-7 they were listed at 21:21:07.67 with `whenElapsed` moved to 21:21:12.46.
  - This Android's alarm settings read `min_futurity=+5s0ms`.
  - Each post came exactly 5.02 s after the cancel: 21:13:35.259, 21:19:50.571 and 21:21:12.471, against moments of 21:13:31.000, 21:19:46.000 and 21:21:08.000.
  - The vibration and the sound came 5.2 to 5.5 s after the end.
- **What the post itself was like:** in its own group, no SILENT, the sound and vibrate keys name it, an ALARM vibration is logged, a heads-up shows with the bell (38-V6a-6-screen.png).
- **Not settled:** I do not know which code path cancels and sets the alarm again; I did not read the code.

1. **The real sequence: all 8 ends ALERTED.**
   - V1, in front: steps 26, 31 and 34, each left in the shade.
   - V2, in the background: steps 26, 31 and 34.
   - V3, asleep: steps 26 and 31.
   - At every end:
     - `flags=AUTO_CANCEL` and `originalFlags=AUTO_CANCEL`, with no SILENT;
     - `groupKey=…|g:ccr-group:timer-end`;
     - summary 2147483647 in the same group, `flags=AUTO_CANCEL|GROUP_SUMMARY`, `groupAlertBehavior=2`;
     - `mSound`/`mVibrateNotificationKey` name the timer;
     - an ALARM entry in vibrator_manager, and a USAGE_ALARM player started about 0.92 s after the post and stopped about 1.97 s later;
     - the bell in the shade.
   - The same 10 to 17 s later.
   - No record of the package ever carried "Aggregate" or AUTOGROUP_SUMMARY.
2. **This morning's case (V4): ALERTED.**
   - Three reminders were posted in `g:ccr-group:cell-age` with summary 2147483646, all without SILENT. Only id 3 sounded (keys, one NOTIFICATION vibration, one player).
   - 70.5 s later the end of step 26 came with the three reminders in the shade. It had its own group, no SILENT, the keys named it, ALARM vibration at 21:00:21.918, player piid:151, and the bell.
3. **Silenced, moved into an automatic group, or a lone summary left: none in 28 timer ends.**
   - Nothing was silenced and nothing moved into `g:Aggregate_`.
   - No lone summary was left: swiping or touching the last timer end removed its summary at once (V7a, V7b).
   - A stopped timer's summary alarm that rang while A was in the shade made no sound and no vibration (V5).
   - The only fault is the late post above.
4. **The package:**
   - **Copy:** /tmp/claude-1000/s/999080772659/scratchpad/k14-verify/universal-ccr-checklist-trip-ffbd3da.apk, 70125571 bytes, sha256 `9451194c3a6da972504510fa9da6fc9cf903cd51841032b3be6c3e84428a7c99` (the same as build/app/outputs/flutter-apk/app-release.apk).
   - **Signer:** CN=Android Debug, SHA-256 `a95198205ad999f7f152e50013bcd07cbb1efb7cbac7ed6619cf1293dfdbd6c2`, the same as package 12.
   - **Permissions:** the same as trip-release-package-12.md; a `diff` with its log is empty, and there is no INTERNET.
   - **Install over the old package:** `adb install -r` of the new package over 864f610 gave "Success". The units, the cells and the run in progress were kept. The pending reminder of unit O was kept at the same time, and its summary was added for the same moment.

## The device, build and install (point 3)
- **Commit tested:** ffbd3da99c34275fcbf9f01269cf81e1baf5970f. `git status --short` was empty before and after; build/ and .dart_tool/ are ignored.
- **Instance:** 14ef274a-c051-40d2-b3dc-0d79c5df75a3, named k14-verify, recipe dba512d7-021a-4f18-8fe5-38d4548dbcfb, `--max-run-duration 180`. There was one instance, so no fanout run id.
  - `gmsaas doctor` exited 0 ("Authentication OK. Android SDK OK.").
  - `instances start` exited 0, and `instances get` showed it ONLINE.
  - `adbconnect` gave localhost:42667, and localhost:39451 after the reboot.
- **Android:** 16, 570x1230. `getprop ro.build.fingerprint` = `google/cloud_arm/cloud_arm:16/BP2A.250605.031.A3/3812:user/release-keys,p1`.
- **Flags:** `device_config` reads `notification_force_grouping=true`, `notification_silent_flag=true`, `check_autogroup_before_post=true`, `notification_force_group_singletons=true`, `polite_notifications=true`. `aflags list` answered "Error: must be root".
- **Step 1 (D70 a):** `generate.py folder docs/content <scratch>/gen` exited 0, and `cmp` with assets/checklists/ exited 0 for app-texts.json, cell-types.json and sidewinder.json.
- **Step 2, the build:** `flutter build apk --release` exited 0, "✓ Built build/app/outputs/flutter-apk/app-release.apk (70.1MB)".
  - `aapt2 dump badging`: `name='io.github.arnauddupuis.universalccrchecklist' versionCode='1' versionName='1.0.0'`, minSdk 34, targetSdk 36, label 'CCR Checklist'.
  - `aapt2 dump permissions` lists RECEIVE_BOOT_COMPLETED, SCHEDULE_EXACT_ALARM, VIBRATE and POST_NOTIFICATIONS, plus the permission and the uses-permission `io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. `grep -c INTERNET` gives 0.
  - `apksigner verify --print-certs` exited 0.
- **Step 3, the old package and the install over it: right.**
  - **The old package:** 864f610, sha256 e966f2a5…ea57, as expected. Install "Success".
  - **What I entered in it:**
    - the disclaimer accepted;
    - unit X "Invented Quiet Unit" (Sidewinder) with 3 galvanic cells and no dates;
    - unit O "Invented Old Reminder Unit" with cell 1 galvanic, installed 2026-12-10;
    - notifications allowed from unit O's notice;
    - a run on unit X in Metric, "Invented Reef", left in progress.
  - **Alarms of the old package:** 1 alarm, RTC_WAKEUP 2027-11-10 09:00:00.000, window +1h, PendingIntent requestCode 1.
  - **The new package over it:** `adb install -r` said "Success". The application was opened, sent home, and 20 s later `dumpsys alarm` showed 2 alarms at 2027-11-10 09:00:00.000: requestCode 1 (the reminder, the same PendingIntentRecord as before) and requestCode 2147483646 (the cell-age summary). `run-as` was not used.

## One table, one row per end of a timer
Definitions:
- S1 is the flags at the post and the group; "own" = `…|g:ccr-group:timer-end`. Every row is `AUTO_CANCEL`/`AUTO_CANCEL`, with no SILENT, both at the post and 5 to 17 s later.
- S2 is the number of records and the summary 2147483647. The summary is always in the same group, `AUTO_CANCEL|GROUP_SUMMARY`, gAB=2, and never shows "Aggregate" or AUTOGROUP.
- S3 is what the sound and vibrate keys name.
- S4 is the ALARM entry of vibrator_manager (always "ignored_unsupported", 1 ms).
- S5 is the USAGE_ALARM player start.
- S6 is the order of the summary and the child.

| End | In the shade before | State | S1 at post / later | S2 | S3 | S4 | S5 | S6 | Bell | Verdict |
|---|---|---|---|---|---|---|---|---|---|---|
| V1-26 | nothing of the app | front | own / own | 2 | 26 | 20:18:17.913 | 20:18:17.930 | child first, +12 ms | yes | ALERTED |
| V1-31 | 26 | front | own / own | 3 | 31 | 20:22:15.908 | 20:22:15.925 | summary already there (re-posted +9 ms) | yes | ALERTED |
| V1-34 | 26, 31 | front | own / own | 4 | 34 | 20:27:45.911 | 20:27:45.933 | summary there (+8 ms) | yes | ALERTED |
| V2-26 | nothing | background | own / own | 2 | 26 | 20:35:36.908 | 20:35:36.925 | child first, +7 ms | yes | ALERTED |
| V2-31 | 26 | background | own / own | 3 | 31 | 20:39:24.914 | 20:39:24.932 | summary there (+7 ms) | yes | ALERTED |
| V2-34 | 26, 31 | background | own / own | 4 | 34 | 20:45:01.909 | 20:45:01.923 | summary there (+9 ms) | yes | ALERTED |
| V3-26 | nothing | asleep (Asleep at +10 s) | own / own | 2 | 26 (still at +18 s) | 20:47:16.921 | 20:47:16.932 | summary first, child +7 ms | yes, after waking | ALERTED |
| V3-31 | 26 | asleep | own / own | 3 | 31 | 20:51:22.911 | 20:51:22.927 | summary there | (not taken) | ALERTED |
| V4-26 | 3 reminders + 2147483646 | front | own / own | 6 | 26 | 21:00:21.918 | 21:00:21.930 | summary first, child +4 ms | yes | ALERTED |
| V5-C26 | 3 reminders, 31 running | front | own | 6 | (not read) | 21:06:53.908 | 21:06:53.924 | child first, +8 ms | – | ALERTED |
| V5-C31 | 26 + reminders | front | own | 7 | 31 (still 20 s later) | 21:08:10.907 | 21:08:10.922 | summary there | – | ALERTED |
| V5-D26 | reminders, 31 running | front | own | – | – | 21:10:10.907 | 21:10:10.921 | – | – | ALERTED |
| V5-E26 (Stop on 31 1.13 s after) | reminders | front | own / own | 6 | 26 | 21:11:37.912 | 21:11:37.929–39.893, not cut | child first, +7 ms | – | ALERTED |
| V6a-1 (front 0.97 s before) | reminders | background → front | own / own | 6 | 26 | **21:13:36.162** | **21:13:36.175** | summary first, +8 ms; **posted 4.26 s late** | – | ALERTED LATE |
| V6a-2 (front 1.07 s before) | reminders | → front | own / own | 6 | 26 | 21:14:42.907 | 21:14:42.925 | child first, +9 ms | – | ALERTED |
| V6a-3 (0.32 s after) | reminders | → front | own / own | 6 | 26 | 21:15:52.917 | 21:15:52.932 | summary first, +8 ms | – | ALERTED |
| V6a-4 (0.15 s after) | reminders | → front | own / own | 6 | 26 | 21:17:04.934 | 21:17:04.948 | summary first, +8 ms | – | ALERTED |
| V6a-5 (0.54 s after) | reminders | → front | own / own | 6 | 26 | 21:18:16.909 | 21:18:16.930 | child first, +8 ms | – | ALERTED |
| V6a-6 (0.6 s before) | reminders | → front | own | 6 | 26 | **21:19:51.478** | – | summary first, +11 ms; **posted 4.57 s late** | heads-up with bell | ALERTED LATE |
| V6a-7 (0.71 s before) | reminders | → front | own | 6 | – | (focus 21:21:12.688) | flash 21:21:13.390 | summary first, +8 ms; **posted 4.47 s late** | – | ALERTED LATE |
| V6b-1 (Stop 31, 0.69 s before) | reminders | front | own / own | 6 | 26 | 21:23:42.908 | 21:23:42.923 | child first, +6 ms | – | ALERTED |
| V6b-2 (Stop 0.25 s before) | reminders | front | own / own | 6 | 26 | 21:25:10.916 | 21:25:10.932 | summary first, +7 ms | – | ALERTED |
| V6b-3 (Stop 0.05 s after) | reminders | front | own / own | 6 | 26 | 21:26:32.908 | 21:26:32.924 | child first, +8 ms | – | ALERTED |
| V6b-4 (Stop 0.83 s after) | reminders | front | own / own | 6 | 26 | 21:27:54.909 | 21:27:54.926–56.896 | child first, +6 ms | – | ALERTED |
| V6b-5 (Stop 1.11 s after) | reminders | front | own / own | 6 | 26 | 21:29:17.909 | 21:29:17.926–19.903 | child first, +9 ms | – | ALERTED |
| V7b-26 | reminders | background | own | – | – | 21:32:03.909 | 21:32:03.924 | – | – | ALERTED |
| V8-26 (app swiped from recents, `pidof` empty) | reminders | not running | own / own | 6 | 26 | 21:33:58.983 | 21:33:59.000 | child first, +11 ms; post +78 ms after the moment | yes | ALERTED |
| V8-31 (second end) | 26 + reminders | process started by the receiver, no activity | own / own | 7 | 31 | 21:35:44.915 | 21:35:44.932 | summary in the shade 106 s before the child (postElapsed 5062465 against 5168386) | yes | ALERTED |

## Points 7 to 12
- **V5, nothing taken out of the shade by a button: right.**
  - **State:** A = the end of step 26 in the shade, with the 3 reminders; B = step 31 running.
  - **Stop on B** (21:01:36): A stays in its group with summary 2147483647, 6 records, no Aggregate. B's summary alarm was left pending at 21:04:25. Picture 32.
  - **"Run again" on B, then Stop again:** the same. The summary alarm moved to 21:04:52 (one alarm). Picture 33.
  - **The left summary rang** at 21:04:52.003: no vibration, no player, A still there.
  - **Within 2 s (V5-E):** Stop on 31 at 21:11:38.139, 1.13 s after A was posted.
    - A stayed in the shade.
    - Its ALARM entry is the same as for an end left alone ("ignored_unsupported", 1 ms, the full pattern listed). There is no vibrator, so no cancel status can be compared.
    - The player was started at 21:11:37.929 and stopped by "onCompletion()" at 21:11:39.893 (1.964 s, against 1.983 s for an end left alone): not cut.
    - My first two tries missed the 2 s window because the scrolling took too long. Both of those ends still alerted.
- **V6, the diver picks up the phone: right, except the late case.**
  - (a) Return by the launcher intent, offsets −1.0 to +1.0 s plus 2 repeats: 7 ends. All alerted in their group with the summary. 3 were late by 4.3 to 4.6 s (above).
  - (b) Stop on 31 at offsets −0.69 to +1.11 s: 5 of 5 on time. Each Stop cancelled only 31's alarm (Removal history).
- **V7, what is left:**
  - (a) Swipe of the only timer end (21:29:53): its summary 2147483647 disappeared with it. 4 records were left (the reminders and 2147483646), no Aggregate. 40 s later, start and stop of step 31 ("Held 0:02 of 3 min"): no lone summary, alarms only those of 2027. Right.
  - (b) Touch: the child and its summary were gone and the application opened on step 26. Right.
  - (c) Two ends, collapsed: one card "CCR Checklist · now", count 2, with "End of a timer Step 31: 3 min reached." and "End of a timer Step 26: 60 s reached.". Expanded: the two rows. The summary's own title "Timer alerts" is never shown. "Clear all" left 0 records. Right.
- **V8, two timers pending and the application not running: right.** The table rows V8-26 and V8-31. The second end was not silenced and not grouped by Android.
- **V9, a reminder after a restart: right.**
  - **Before:** 4 alarms:
    - 2027-05-28 09:00 ×2, requestCode 4 (a reminder of unit Y) and 2147483646 (the one cell-age summary, at the earliest child);
    - 2027-10-10 09:00, requestCode 5 (unit Y);
    - 2027-11-10 09:00, requestCode 2 (unit O; its id changed from 1 to 2 after the revoke and allow of V4, which had left 0 alarms while refused).
  - **Wait and reboot:** `stopped=false`; 2 min; `adb reboot` at 21:41:28; `boot_completed` at 21:42:24.
  - **After 90 s, before any launch:**
    - `stopped=false`;
    - pid 4476, from logcat "Start proc 4476:…/u0a120 for broadcast {…/com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver}";
    - the same 4 alarms at the same times;
    - the shade empty (a reboot clears it).
  - **Opened:** the run, with step 14 at "1 h 30 min", and the three units were there.
- **Point 12, the rest:**
  - Step 14, typed 1 and 30, reads "14. Note surface interval before this dive: 1 h 30 min".
  - Step "3. Check age of sensors" reads "Cell 1: no installation date, so its age cannot be counted." with its info lines.
  - The home screen shows "Checklist in progress … Continue the checklist" and the units.
  - An expanded timer notification reads "End of a timer / Step 26: 60 s reached.".
  - All right.

## Index of the pictures
All are in /tmp/claude-1000/s/999080772659/scratchpad/k14-verify/; the runs/ pictures are in its runs/ subfolder. I looked at each one I describe.
- 01-old-start.png: the disclaimer.
- 10-cellO1.png: unit O's cell.
- 15-run-start.png: the run.
- 30 and 31-V7c-two-ends-collapsed/expanded.png
- 32 and 33-V5-after-stop1/2.png
- 34-check.png
- 35-V5-E-before.png and 36-V5-E-after-stop.png: "Held 2:46", the critical warning.
- 37-V6-pos26.png
- 38-V6a-6-screen.png: the late heads-up.
- 39-V6b-where.png
- 41-V7a-after-swipe.png and 42-V7a-after-startstop.png
- 43-unitY-cells.png: the Info lines of 2026-12-24.
- 44-V7b-after-touch.png
- 45-V8-recents.png
- 52-run-top.png, 53 and 54-step14(-typed).png, 56-run-steps1.png, 57-home.png
- 59-timer-notification-expanded.png
- 60-after-reboot-open.png, 62 and 63-after-reboot-home-units/unitO.png
- runs/V1-26-shade.png, runs/V1-31-shade.png, runs/V1-34-shade.png: the new end on its own row with the bell, older ends grouped "CCR Checklist · 5m, 2".
- runs/V2-31-shade.png, runs/V3-26-shade.png, runs/V4-26-shade.png
- runs/V6b-1-screen.png, runs/V6b-5-screen.png, runs/V6b-2-b/c-*.png

## WHAT STILL LOOKS WRONG, IN THE ORDER A DIVER WOULD MIND
1. **An end can alert 4.3 to 4.6 s late** when the diver opens the application within about a second before it. The sound and vibration come about 5 s after the moment the screen shows "Time reached". It happened 3 of 3 times at 0.6 to 1.0 s before. The records point to the application cancelling and setting the alarm again, with Android's minimum delay of 5 s.
2. **The summary's title "Timer alerts" / "Cell age reminders" is never shown.** The group header reads "CCR Checklist". This is a remark only.
3. **Unit O's reminder changed id (1 → 2)** after notifications were revoked and allowed again. Its time was kept. This is a remark only.

## What I could not do, or did differently
- I cannot hear the sound, and there is no vibrator: the ALARM entries are "ignored_unsupported", so "cut early" can only be judged from the player and the entry.
- The 2 s case of V5 took 3 tries (the first two missed the window).
- The Flutter UI dump was stale after scrolling, so I tapped from screenshots with fixed coordinates.
- V6 used the launcher intent (`am start -a MAIN -c LAUNCHER`, "brought to the front"), not a tap on a launcher icon.
- V6 has no shade pictures (noshade, for speed).
- S5's "playAsync" line does not exist in this build's logcat; I used "RingtonePlayer … player.start piid:N".
- `aflags` needs root.
- K14c item 4 (the delay before a post is listed) was not measured separately.

## The instance
`gmsaas instances stop 14ef274a-c051-40d2-b3dc-0d79c5df75a3` at 2026-12-10T21:45:07Z exited 0. `gmsaas instances list` after:
```
UUID                                  NAME             ADB SERIAL    STATE
------------------------------------  ---------------  ------------  --------
d2e32707-e1b8-4ed2-9606-9593fe0f6a9c  demo-android-16  0.0.0.0       RECYCLED
```
k14-verify is no longer listed. demo-android-16 is not ours, and I did not touch it.

`git status --short` of the checkout at the end is empty (HEAD ffbd3da). I committed and changed nothing.

## Files
Everything is in /tmp/claude-1000/s/999080772659/scratchpad/k14-verify/ (131 MB, most of it the 70 MB package copy):
- results.md: the notes written after every run;
- runs/: the dumps of every end;
- one log per command;
- gen/: the generated checklist files.

## Questions for Arnaud
none
