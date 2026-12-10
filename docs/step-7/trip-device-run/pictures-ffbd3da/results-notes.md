# K14 verify (package ffbd3da) — running notes
Every value typed in the application is INVENTED.

## 0. Checkout
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_f362a5c8-b3a-1: HEAD ffbd3da, git status --short empty (before).

## 1. Before the build (D70 a)
- generate.py folder docs/content <scratch>/gen: exit 0 (app-texts.json, cell-types.json, sidewinder.json written).
- cmp with assets/checklists/: all three exit 0 (identical). Build allowed.

## 2. Build
- flutter build apk --release: exit 0, "✓ Built build/app/outputs/flutter-apk/app-release.apk (70.1MB)" (Gradle assembleRelease 47.7s).
- app-release.apk 70125571 bytes, sha256 9451194c3a6da972504510fa9da6fc9cf903cd51841032b3be6c3e84428a7c99.
- badging: name='io.github.arnauddupuis.universalccrchecklist' versionCode='1' versionName='1.0.0'; minSdk 34; targetSdk 36; label 'CCR Checklist'.
- permissions: RECEIVE_BOOT_COMPLETED, SCHEDULE_EXACT_ALARM, VIBRATE, POST_NOTIFICATIONS, permission+uses DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION. Same list as trip-release-package-12.md; INTERNET count 0.
- apksigner exit 0: CN=Android Debug, SHA-256 a95198205ad999f7f152e50013bcd07cbb1efb7cbac7ed6619cf1293dfdbd6c2 (same as package 12).
- Copy: <scratch>/universal-ccr-checklist-trip-ffbd3da.apk, 70125571 bytes, sha256 9451194c...7c99 (same).

## Device
- Instance 14ef274a-c051-40d2-b3dc-0d79c5df75a3 "k14-verify", recipe dba512d7-..., --max-run-duration 180, ONLINE; adb localhost:42667.
- Fingerprint google/cloud_arm/cloud_arm:16/BP2A.250605.031.A3/3812:user/release-keys,p1 ; Android 16; 570x1230.
- device_config (systemui): check_autogroup_before_post=true, notification_force_grouping=true, notification_silent_flag=true, autogroup_summary_icon_update=true, cross_app_polite_notifications=true, notification_force_group_singletons=true, polite_notifications=true, polite_notifications_attn_update=true. `aflags list`: "Error: must be root".

## 3. Old package, then the new one over it
- Old package build/trip/before/universal-ccr-checklist-trip-864f610.apk sha256 e966f2a5...ea57 (as expected). adb install: Success.
- Disclaimer accepted ("Do not show anymore" left unchecked). Unit X "Invented Quiet Unit" (Sidewinder), 3 galvanic cells, no dates. Unit O "Invented Old Reminder Unit" (Sidewinder), cell 1 galvanic installed 2026-12-10 (INVENTED), cells 2 and 3 not entered. "Allow notifications" from unit O's notice -> Android dialog ALLOW: POST_NOTIFICATIONS granted=true (USER_SET); SCHEDULE_EXACT_ALARM appops: default. 0 records in the shade.
- Run on unit X: Metric, location "Invented Reef", left in progress (0 of 34).
- dumpsys alarm, old package (before the install over): 1 alarm: RTC_WAKEUP origWhen 2027-11-10 09:00:00.000 window +1h flags 0x20, ScheduledNotificationReceiver, PendingIntentRecord 1e34d43.
- adb install -r new package at 20:14:19-20:14:25: "Performing Streamed Install / Success". Right after (no start): same 1 alarm (1e34d43). POST_NOTIFICATIONS still granted.
- Start 20:14:28: disclaimer; Accept -> the run screen of unit X with "Invented Reef" (run kept). HOME 20:14:45, +20 s:
  - 2 alarms: RTC_WAKEUP 2027-11-10 09:00:00.000 window +1h, PI 1e34d43 = requestCode 1 (the reminder of unit O); PI 9c92f8a = requestCode 2147483646 (the cell-age summary), same moment. (dumpsys activity intents.)
  - Verdict: right (reminder kept at the same time, its summary added for the same moment).

## Grants before V1
- Step 26 notice "Allow exact alarms" -> Settings "Alarms & reminders" switch ON: appops SCHEDULE_EXACT_ALARM allow. The notice then read "The phone will alert at the end of a timer, also when it is locked or the application is in the background."

## V1 (front, unit X, shade empty of the app at the start)
- V1-26: touch 20:17:16.78; posted 20:18:17.007 (60.2 s). Child flags=AUTO_CANCEL/AUTO_CANCEL, groupKey …|g:ccr-group:timer-end, importance 4, gAB=0, mIsInterruptive=true. Summary 2147483647 flags=AUTO_CANCEL|GROUP_SUMMARY, same group, gAB=2, title 'Timer alerts', when 20:18:17.015. postElapsed child 521382, summary 521394 (child first, +12 ms). 2 records, no Aggregate/AUTOGROUP. Keys = 2000100026. ALARM vib 20:18:17.913. Player piid:79 USAGE_ALARM started 20:18:17.930 stopped 20:18:19.900; RingtonePlayer "player.start piid:79" (this build's logcat prints "requesting AudioFocus"/"player.start", no "playAsync" line). Shade: one row "End of a timer · now" + bell. LATE 20:18:29.36: unchanged (no SILENT, own group), keys back to null. VERDICT ALERTED.
- V1-31: touch 20:19:14.62 (26 left in the shade); posted 20:22:15.004 (180.4 s). flags=AUTO_CANCEL/AUTO_CANCEL, …|g:ccr-group:timer-end; summary when updated to 20:22:15.013 (postElapsed still 521394: the summary kept its first post time; child 759379). 3 records, no Aggregate. Keys = 2000100031. ALARM vib 20:22:15.908; player piid:87 USAGE_ALARM started 20:22:15.925 stopped 20:22:17.904; "Alerted" in the shade. LATE 20:22:26.30: unchanged, 26 also still AUTO_CANCEL only in its group. VERDICT ALERTED.
- V1-34: touch 20:22:44.40 (26 and 31 in the shade); posted 20:27:45.005 (300.6 s). flags=AUTO_CANCEL/AUTO_CANCEL, …|g:ccr-group:timer-end; summary when 20:27:45.013 (postElapsed 521394; child 1089379). 4 records, no Aggregate. Keys = 2000100034. ALARM vib 20:27:45.911; player piid:95 USAGE_ALARM started 20:27:45.933 stopped 20:27:47.917; RingtonePlayer player.start piid:95; shade "Alerted". LATE 20:27:56.42 unchanged. VERDICT ALERTED.
- V1 shade pictures: V1-26 one row + bell; V1-31: two rows ("now" with bell, 26 "3m"); V1-34: "End of a timer · now" + bell on its own row, then a group row "CCR Checklist · 5m" with count 2 listing "End of a timer Step 31: 3 min reached." and "End of a timer Step 26: 60 s reached.".
- Cleared all at 20:28:13.66: 0 records.

## V2 (background; home key right after each start)
- Button labels after an end: "Keep going with the timer of step N" / "Run the timer of step N again". 
- V2-26: touch (Run again) 20:34:35.65 + HOME (launcher top); posted 20:35:36.004 (60.4 s). flags AUTO_CANCEL/AUTO_CANCEL, …|g:ccr-group:timer-end; summary posted 20:35:36.012 (postElapsed child 1560379, summary 1560386: child first, +7 ms). 2 records, no Aggregate. Keys = 2000100026. ALARM vib 20:35:36.908; player piid:103 started 20:35:36.925 stopped 20:35:38.901; "Alerted". LATE 20:35:47.32 unchanged. VERDICT ALERTED.
- V2-31: app back by launcher intent, touch (Run again) 20:36:23.73 + HOME. dumpsys alarm then: two exact alarms (window 0, flags 0x5) at 20:39:24.000 (child and summary), plus the two of unit O at 2027-11-10 09:00.
- V2-31: posted 20:39:24.009 (180.3 s), 26 in the shade. flags AUTO_CANCEL/AUTO_CANCEL, own group; summary when 20:39:24.016 (postElapsed 1560386 kept; child 1788384). 3 records, no Aggregate. Keys = 2000100031. ALARM vib 20:39:24.914; player piid:111 started 20:39:24.932 stopped 20:39:26.900; Alerted. LATE 20:39:35.65 unchanged. VERDICT ALERTED.
- V2-34: touch 20:40:00.81 + HOME (26, 31 in the shade); exact alarms child+summary 20:45:01.000; posted 20:45:01.005 (300.2 s). flags AUTO_CANCEL/AUTO_CANCEL own group; summary when 20:45:01.014 (postElapsed 1560386 kept; child 2125381). 4 records, no Aggregate. Keys = 2000100034. ALARM vib 20:45:01.909; player piid:119 started 20:45:01.923 stopped 20:45:03.900; Alerted. LATE 20:45:12.28 unchanged. VERDICT ALERTED.
- V3-26 (asleep): shade cleared 20:45:29.55 (0 records); touch (Run again) 20:46:15.15 + KEYCODE_SLEEP (mWakefulness=Asleep); posted 20:47:16.017 (60.9 s). Signs at 20:47:26.60: mWakefulness=Asleep; flags AUTO_CANCEL/AUTO_CANCEL own group; summary when 20:47:16.006 (postElapsed summary 2260385, child 2260392: SUMMARY FIRST, -7 ms... child after). 2 records, no Aggregate. Keys = 2000100026. ALARM vib 20:47:16.921; player piid:127 started 20:47:16.932 stopped 20:47:18.913. LATE 20:47:34.85 unchanged (keys still name it). Woken (KEYCODE_WAKEUP + dismiss-keyguard): shade one card 'CCR Checklist · now' + bell, 'End of a timer / Step 26: 60 s reached.' VERDICT ALERTED.
- V3-31 (asleep, 26 in the shade): touch (Run again) 20:48:21.00 + SLEEP (Asleep); exact alarms at 20:51:22.000; posted 20:51:22.005 (181.0 s). Signs at 20:51:32.72: mWakefulness=Asleep; flags AUTO_CANCEL/AUTO_CANCEL own group; summary when 20:51:22.019 (postElapsed 2260385 kept; child 2506381). 3 records, no Aggregate. Keys = 2000100031. ALARM vib 20:51:22.911; player piid:135 started 20:51:22.927 stopped 20:51:24.890; RingtonePlayer player.start piid:135. LATE 20:51:39.93 unchanged. VERDICT ALERTED.

## V7 (c) two timer ends in the shade (the two of V3)
- Collapsed (30-V7c-two-ends-collapsed.png): ONE card "CCR Checklist · now", count chip "2", lines "End of a timer Step 31: 3 min reached." and "End of a timer Step 26: 60 s reached.". The summary's own title 'Timer alerts' is NOT shown anywhere.
- Expanded (31-V7c-two-ends-expanded.png): header "CCR Checklist · now", then "End of a timer / Step 31: 3 min reached." and "End of a timer · 4m / Step 26: 60 s reached.".
- Clear all 20:52:15.81: 0 records of the package.

## V4 (the case of this morning)
- pm revoke POST_NOTIFICATIONS (exit 0) + pm clear-permission-flags user-set user-fixed (exit 0) at ~20:52:20: granted=false. After the restart of the app: dumpsys alarm: 0 alarms of the package (unit O's reminder and summary gone while notifications refused).
- Unit Y "Invented Reminder Unit" (Sidewinder), INVENTED cells: 1 galvanic made 2025-12 installed 2025-12-24; 2 galvanic made 2025-06-24 installed 2026-11-10; 3 solid state sensor installed 2021-12-24. Unit screen (43-unitY-cells.png): "Info: Nearing its end of life: on 2026-12-24 it reaches 12 months from its installation." / "Info: Nearing an age limit: on 2026-12-24 it reaches 18 months from its manufacture." / "Info: Nearing an age limit: on 2026-12-24 it reaches 5 years from its installation.". 0 records in the shade.
- Step 26 notice "The phone will not sound, vibrate or alert at the end of a timer ... notifications are not allowed" -> "Allow notifications" -> ALLOW at 20:59:10.73-.77.
- Reminders posted: summary 2147483646 (cell-age, importance 3, flags AUTO_CANCEL|GROUP_SUMMARY, gAB=2, title 'Cell age reminders') when 20:59:10.835 postElapsed 2975212; id 3 (cell 1) 20:59:10.838 (2975214); id 6 (cell 2) 20:59:10.868 (2975242); id 7 (cell 3) 20:59:10.880 (2975254). Each flags=AUTO_CANCEL/AUTO_CANCEL, groupKey …|g:ccr-group:cell-age, gAB=0. No Aggregate/AUTOGROUP. SUMMARY POSTED FIRST (2 ms before id 3).
- Which sounded: keys name id 3 (cell 1); ONE NOTIFICATION vibration 20:59:11.543; ONE player piid:143 USAGE_NOTIFICATION started 20:59:11.558 stopped 20:59:13.518. Ids 6 and 7: no SILENT flag, mIsInterruptive=true, but no vibration or player of their own (one alert per burst, as expected of Android; not a fault).
- V4-26: "Run the timer of step 26 again" touched 20:59:20.91 (front); posted 21:00:21.011 (60.1 s; 70.5 s after the reminder alert), 3 reminders + their summary in the shade. Timer summary 2147483647 when 21:00:21.003 (postElapsed 3045381) BEFORE the child (3045385, +4 ms). Child flags=AUTO_CANCEL/AUTO_CANCEL, …|g:ccr-group:timer-end, gAB=0. 6 records, no Aggregate. Keys = 2000100026. ALARM vib 21:00:21.918; player piid:151 USAGE_ALARM started 21:00:21.930 stopped 21:00:23.913; "Alerted". LATE 21:00:32.71: unchanged; reminders still in g:ccr-group:cell-age without SILENT. VERDICT ALERTED.
- Reminder texts: 'Invented Reminder Unit: cell N nears an age limit' / 'Info: On 2026-12-24 it reaches its age limit from its installation.' (cells 1 and 3), '... from its manufacture.' (cell 2). V4 shade picture: 'End of a timer · now' + bell on its own card; a 'CCR Checklist · 1m' group card with count 3 (cell 3, cell 2 lines visible).

## V5 (nothing taken out of the shade by a button)
- After V4, dumpsys alarm: 2027-05-28 09:00 (2 alarms), 2027-10-10 09:00 (1), 2027-11-10 09:00 (1): unit O's reminder is back after notifications were allowed again.
- State: A = end of step 26 (2000100026) in the shade (+ the 3 reminders and both summaries). B = step 31, "Run again" 21:01:24.39: exact alarms child + summary (PI 675871e) at 21:04:25.000.
- Stop on B 21:01:36.07: +3 s: 6 records: A still there (AUTO_CANCEL, g:ccr-group:timer-end), timer summary 2147483647 still there, reminders + 2147483646 there; no Aggregate. Alarms: child's gone, summary's (675871e) LEFT pending at 21:04:25.000. Picture 32-V5-after-stop1.png.
- "Run again" on B 21:01:51.41: same 6 records; alarms: 2 at 21:04:52.000 (summary moved: one alarm only for 675871e).
- Stop on B again 21:02:03.08: same 6 records, no Aggregate; summary alarm left at 21:04:52.000. Picture 33-V5-after-stop2.png: "End of a timer · 1m / Step 26: 60 s reached." card, and "CCR Checklist · 2m" group of 3 reminders. Verdict: right.
- The LEFT summary alarm rang at 21:04:52.003 with A in the shade (summary record 'when' updated to 21:04:52.003, postElapsed unchanged): no new vibration (last ALARM 21:00:21.918), no new player (last piid:151), keys null, A still there in its group, 6 records, no Aggregate; 0 timer alarms left. Verdict: right (nothing sounds a second time, A stays).
- V5-C (first try, MISSED the 2 s window: the scrolling took too long): 31 Run again 21:05:09.84, 26 Run again 21:05:52.12; 26 posted 21:06:53.002 while 31 ran (summary when 21:06:53.011, postElapsed summary 3437386 / child 3437378: child first); ALARM vib 21:06:53.908, player piid:159 started 21:06:53.924; 6 records, no Aggregate: ALERTED (no Stop pressed near it). 31 then ended 21:08:10.002 with 26 + reminders in the shade: own group, no SILENT, keys = 2000100031 (still 30 s later), ALARM vib 21:08:10.907, player piid:167 21:08:10.922, 7 records, no Aggregate: ALERTED (summary record not re-posted: when stays 21:06:53.011).
- V5-D (second try, MISSED again: the semantics dump of Flutter lists offscreen items, I lost the time checking the screen): 31 Run again 21:08:52.00, 26 Run again 21:09:09.12; 26 posted 21:10:10.003, ALARM vib 21:10:10.907, player piid:175 21:10:10.921-21:10:12.934; no stop near it.
- V5-E, WITHIN 2 s: 31 running (since 21:08:52), 26 Run again 21:10:36.71; exact alarms 26 + summary 21:11:37.000, 31 at 21:11:52.000. 26 posted 21:11:37.007 (summary when 21:11:37.014). STOP on 31 tapped 21:11:38.139 (1.13 s after the post; 0.21 s after the player started). Signs: 26 flags AUTO_CANCEL/AUTO_CANCEL, g:ccr-group:timer-end, 6 records, no Aggregate; keys = 2000100026; vibrator_manager ALARM 21:11:37.912 'ignored_unsupported | duration: 1ms', played the full pattern list [0,350,250,350] like every other end (no vibrator on this device: no cancel status to compare; same entry as an end left alone); player piid:183 USAGE_ALARM started 21:11:37.929, stopped 21:11:39.893 by "onCompletion()" (1.964 s; an end left alone: V4 1.983 s, V1-26 1.970 s): NOT cut. LATE 21:11:45: 26 still in the shade, own group, no SILENT. Screen (36-V5-E-after-stop.png): step 31 "Held 2:46 of 3 min." + "Critical warning: The test was stopped before its duration.". Alarms after: only the 2027 ones. Verdict: right.

## V6 (a): app brought back by the launcher intent (am start -a MAIN -c LAUNCHER -n P/.MainActivity: "Activity not started, its current task has been brought to the front") around the end of step 26 (home key right after each start). Moment of the end = the exact alarm, whole second (touch rounded up + 60 s).
- V6a-1 (offset -1.0): touch 21:12:30.61 + HOME; moment 21:13:31.000; app in front 21:13:30.03-.08 (0.97 s BEFORE the moment). Signs at ~21:13:32: NO timer record (4 records: reminders + summary only), keys null. The end was POSTED ONLY AT 21:13:35.259 (summary 21:13:35.250 first, postElapsed 3839625 / child 3839633) = 4.26 s AFTER the moment; then flags AUTO_CANCEL, own group, keys = 2000100026, ALARM vib 21:13:36.162, player piid:191 21:13:36.175-21:13:38.153. ALERTED, BUT 5.2 s LATE (alert) / 4.26 s late (post).
- V6a-2 (-0.5): touch 21:13:41.00; front 21:14:40.93 (1.07 s before moment 21:14:42.000); posted 21:14:42.003 (summary 42.012 after); keys = it; ALARM vib 21:14:42.907; player piid:199 21:14:42.925. ALERTED on time.
- V6a-3 (0.0): touch 21:14:51.88; moment 21:15:52.000; front 21:15:52.32 (0.32 s after); posted 21:15:52.012 (summary 52.004 first); ALARM 21:15:52.917; player piid:207 21:15:52.932. ALERTED.
- V6a-4 (+0.5): touch 21:16:03.22; moment 21:17:04.000; front 21:17:04.15; posted 21:17:04.014 (summary 04.006 first); ALARM 21:17:04.934; player piid:215 21:17:04.948. ALERTED.
- V6a-5 (+1.0): touch 21:17:15.12; moment 21:18:16.000; front 21:18:16.54; posted 21:18:16.004 (summary 16.012 after); ALARM 21:18:16.909; player piid:223 21:18:16.930. ALERTED.
- All five: own group g:ccr-group:timer-end, no SILENT, summary 2147483647 present, 6 records, no Aggregate, also at LATE (+~7 s).
- V6a-6 (repeat of -1.0): touch 21:18:45.97 + HOME; alarms child+summary at 21:19:46.000 still pending at 21:19:45.77 (read 0.37 s after the launcher intent at 21:19:45.40, i.e. 0.6 s before the moment). NO post at the moment: at ~21:19:47-49 no timer record, keys null. POSTED 21:19:50.571 (summary 21:19:50.560 first) = 4.57 s LATE; ALARM vib 21:19:51.478 (5.5 s late); both alarms gone afterwards. Heads-up 'End of a timer · now' + bell on the screen (38-V6a-6-screen.png). REPRODUCED: ALERTED LATE.
- V6a-7 (offset -0.6): touch 21:20:07.46 + HOME; alarms child+summary 21:21:08.000; launcher intent 21:21:07.29 (0.71 s before); at 21:21:07.67 dumpsys alarm lists the two alarms again (new Alarm ids 8ace93a, 1c8a348; origWhen 21:21:08.000 but whenElapsed 4296632 / 4296634, which is 21:21:12.46 by the nowRTC/nowELAPSED pair 21:21:32.821/4316994 of the later dump: the alarms were SET AGAIN and moved 4.46 s later); POSTED 21:21:12.471 (summary 21:21:12.463 first) = 4.47 s late; audio focus USAGE_ALARM 21:21:12.688, flash "alarm state changed: true" 21:21:13.390. ALERTED LATE (3rd time of 3 when the return falls 0.6-1.0 s before the end; on time in V6a-2 at 1.07 s before).
- THE CAUSE IN ANDROID'S RECORDS (dumpsys alarm at 21:21:32.82, runs/V6a-7-alarmstats.log): "Removal history" of u0a120 lists, for ScheduledNotificationReceiver, Reason=alarm_cancelled at 21:21:07.449 and 21:21:07.455 (V6a-7), 21:19:45.549 and .552 (V6a-6), 21:13:30.239 and .243 (V6a-1): the application CANCELLED both pending alarms (child and summary) 0.16-0.21 s after it was brought to the front. The package's last alarm delivery: "last -20s360ms" = 21:21:12.46. The alarm settings of this Android: "min_futurity=+5s0ms". Each late post = the cancel + 5.02 s (21:13:30.243 -> 21:13:35.259; 21:19:45.552 -> 21:19:50.571; 21:21:07.455 -> 21:21:12.471): consistent with the alarm being set again less than 5 s ahead and Android moving it to 5 s after the call. No such cancel near V6a-2..5.
  (Earlier removals of the package: 21:11:38.179 = the Stop on 31 in V5-E; 21:09:09.155 = "Run again" on 26 in V5-D.)

## V6 (b): "Stop" on step 31 (running) around the end of step 26 (app in front, reminders in the shade). Moments = whole second.
- V6b-1 (-1.0): 31 Run again 21:22:26.60; 26 Run again 21:22:41.87; moment 21:23:42.000; STOP 31 at 21:23:41.31 (0.69 s before). 26 posted 21:23:42.003 (summary 42.009); keys = 26; ALARM 21:23:42.908; player piid:247 21:23:42.923-21:23:44.895. Screen: 31 "Held 1:14 of 3 min." ALERTED on time.
- V6b-2 (-0.5): 26 touch 21:24:09.82; moment 21:25:10.000; STOP 21:25:09.75 (0.25 s before). Posted 21:25:10.012 (summary 10.005 first); ALARM 21:25:10.916; player piid:255 21:25:10.932-21:25:12.891. ALERTED.
- V6b-3 (0.0): 26 touch 21:25:31.63; moment 21:26:32.000; STOP 21:26:32.05 (0.05 s after). Posted 21:26:32.003 (summary 32.011); ALARM 21:26:32.908; player piid:263 21:26:32.924. ALERTED.
- V6b-4 (+0.5): 26 touch 21:26:53.90; moment 21:27:54.000; STOP 21:27:54.83 (0.83 s after). Posted 21:27:54.005; ALARM 21:27:54.909; player piid:271 21:27:54.926-21:27:56.896 (1.97 s, not cut). ALERTED.
- V6b-5 (+1.0): 26 touch 21:28:16.69; moment 21:29:17.000; STOP 21:29:18.11 (1.11 s after). Posted 21:29:17.004; ALARM 21:29:17.909; player piid:279 21:29:17.926-21:29:19.903 (1.98 s, not cut). Screen: "Held 1:15 of 3 min." ALERTED.
- All five: own group, no SILENT, summary 2147483647 there, 6 records, no Aggregate, same at LATE (~+7 s). Removal history: one alarm_cancelled per Stop (21:23:41.341, 21:25:09.782, 21:26:32.077, 21:27:54.861, 21:29:18.139) and one per "Run again" of 26 (21:22:41.906 ... 21:28:16.721): the 26 alarm was never cancelled by a Stop of 31. Verdict: right.

## V7 (a) swipe
- Shade before (40-V7a-before-swipe.png): 26's end alone in its card + the reminder group. Swipe of the 26 row at 21:29:53.29-.59.
- +1 s: 4 records: the 3 reminders + 2147483646 only. The timer SUMMARY 2147483647 IS GONE TOO (Android removed it with its last child); no Aggregate; GroupHelper lists only android's own Aggregate_SilentSection. Picture 41-V7a-after-swipe.png: only the reminder group "CCR Checklist · 30m" count 3. +5 s: the same.
- Waited to 21:30:35 (42 s after the swipe); step 31 "Run again" 21:30:36.32, "Stop" 21:30:38.47 (screen "Held 0:02 of 3 min.", 42-V7a-after-startstop.png): 4 records (reminders + their summary), no timer summary, no lone summary; alarms: only the four 2027 ones. Verdict: right.

## V7 (b) touch
- 26 Run again 21:31:02.68, HOME; posted 21:32:03.004 (background). Shade opened (43-V7b-before-touch.png); the notification touched at 21:32:12.34.
- +1 s and +5 s: 4 records (reminders + 2147483646): the timer child AND its summary 2147483647 are gone; no Aggregate. The application is in front (topResumedActivity MainActivity), on step 26 "Time reached: 1:00." (44-V7b-after-touch.png). Verdict: right (no lone summary).
- (V7b-26 itself: ALARM vib 21:32:03.909, player piid:287 21:32:03.924: ALERTED in the background.)
- V8: 31 Run again 21:32:43.30, 26 Run again 21:32:57.18 (both front); alarms 26+summary 21:33:58.000, 31 at 21:35:44.000. Recents (45-V8-recents.png) and the app card swiped up 21:33:04.83-05.19; pidof EMPTY; stopped=false; the 3 alarms still pending.
- V8-26 (app NOT running): posted 21:33:58.078 (78 ms after the moment), child postElapsed 5062454, summary 5062465 (child first, +11 ms); flags AUTO_CANCEL/AUTO_CANCEL, g:ccr-group:timer-end; 6 records; no Aggregate; keys = 2000100026; ALARM vib 21:33:58.983; player piid:295 21:33:59.000; "Alerted". LATE 21:34:10.19 unchanged. The receiver started a process (pidof 21459 afterwards). ALERTED.
- V8-31 (second end; process 21459 started by the first alarm, no activity): posted 21:35:44.011; the summary was ALREADY in the shade (postElapsed 5062465, posted 106 s before the child 5168386; not re-posted: when stays 21:33:58.090); flags AUTO_CANCEL/AUTO_CANCEL, g:ccr-group:timer-end; 7 records; no Aggregate; keys = 2000100031; ALARM vib 21:35:44.915; player piid:303 21:35:44.932; "Alerted". LATE 21:35:56.06 (+12 s): unchanged, no SILENT, own group. ALERTED. Verdict V8: right.

## 12. The rest
- App reopened by the launcher at ~21:36:30 (the process 21459 from V8 had no activity): disclaimer, Accept -> the run of unit X, "Invented Reef", Metric, 2026-12-10 20:13 kept (52-run-top.png).
- Step 14 typed 1 (h) and 30 (min): the step reads "14. Note surface interval before this dive: 1 h 30 min" (54-step14-typed.png). Right.
- Cell ages row: step "3. Check age of sensors": "Cell 1: no installation date, so its age cannot be counted." + "Info: Its installation date is missing." + the manufacture info (56-run-steps1.png). Right (unit X has no dates).
- Home (57-home.png): "Checklist in progress: Predive Checklist, Invented Quiet Unit, 2026-12-10", "Continue the checklist", "Your units", Invented Quiet Unit card. Right.
- Timer notification expanded (59-timer-notification-expanded.png): group header "CCR Checklist · 3m"; "End of a timer · 3m / Step 31: 3 min reached."; expanded "End of a timer / Step 26: 60 s reached.". Title and text as before. Right.

## V9 (restart)
- Before (21:39:21, app sent home): 4 alarms of the package: 2027-05-28 09:00 x2 (PI a82b201 = requestCode 4, a unit Y reminder; PI 97b78da = requestCode 2147483646, the cell-age summary), 2027-10-10 09:00 (aa1be94 = requestCode 5, unit Y), 2027-11-10 09:00 (1989683 = requestCode 2: unit O's reminder; its id changed from 1 to 2 after the revoke/allow of V4). All RTC_WAKEUP window +1h flags 0x20. The ONE cell-age summary is pending at the earliest child (2027-05-28), none separately for unit O. stopped=false.
- adb reboot at 21:41:28 (exit 0), 2 min after stopped=false was read at 21:39:21 (app untouched since). Reconnected: gmsaas instances get ONLINE; adbconnect -> localhost:39451 (serial changed). sys.boot_completed=1 at 21:42:24; wm dismiss-keyguard; svc power stayon true. 90 s, BEFORE ANY LAUNCH (21:43:59):
  - stopped=false; pidof 4476 (logcat: "21:41:55.865 I/ActivityManager: Start proc 4476:io.github.arnauddupuis.universalccrchecklist/u0a120 for broadcast {io.github.arnauddupuis.universalccrchecklist/com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver}").
  - dumpsys alarm: the SAME 4 alarms at the SAME times: 2027-05-28 09:00 (74b8090 = requestCode 2147483646, 81fcdaf = 4), 2027-10-10 09:00 (f00189a = 5), 2027-11-10 09:00 (758a4c1 = 2, unit O). Right.
  - shade: 0 records of the package (Android does not keep notifications over a reboot).
- Then opened: disclaimer, Accept -> the run of unit X with step 14 "1 h 30 min" (60-after-reboot-open.png); home: "Checklist in progress ... Invented Quiet Unit", units Invented Quiet Unit, Invented Old Reminder Unit (63-after-reboot-unitO.png), Invented Reminder Unit (62-...). Right.

## 13. Instance stopped
- gmsaas instances stop 14ef274a-c051-40d2-b3dc-0d79c5df75a3 at 2026-12-10T21:45:07Z: exit 0. gmsaas instances list after:
  UUID d2e32707-e1b8-4ed2-9606-9593fe0f6a9c  demo-android-16  0.0.0.0  RECYCLED   (not ours, untouched). k14-verify no longer listed.
- Checkout at the end: HEAD ffbd3da99c34275fcbf9f01269cf81e1baf5970f, git status --short empty (build/ and .dart_tool/ are ignored).

---
# FINAL REPORT (same text as the hand-back)
See the hand-back message of the device tester (K14 verify, package ffbd3da); its key finding: every one of the 28 observed timer ends alerted in its own group, none SILENT, none in g:Aggregate_; BUT when the application is brought to the front 0.6-1.0 s before an end, the application cancels and sets again the alarm and Android posts it 4.3-4.6 s late (3 of 3 such cases; V6a-1, V6a-6, V6a-7).
