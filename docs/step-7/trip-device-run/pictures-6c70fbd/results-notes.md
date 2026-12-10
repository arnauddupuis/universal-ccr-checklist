# K15 verify (package 6c70fbd) - running notes
Every value typed in the application is INVENTED.

## 0. Checkout
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_bb2254ae-060-1: HEAD 6c70fbd (6c70fbdbe4e9d92d780580cf6b2c279947a9cbef), git status --short empty (before).

## 1. Before the build (D70 a)
- generate.py folder docs/content <scratch>/gen: exit 0; cmp app-texts.json, cell-types.json, sidewinder.json: all exit 0. Build allowed.

## 2. Build
- flutter build apk --release: exit 0, "✓ Built build/app/outputs/flutter-apk/app-release.apk (70.1MB)" (Gradle 49.5s).
- 70125571 bytes, sha256 0cd1020a813b4f07bea4e138b8f599d5fa6d8b84c59d4a5a04593f221cc3539c.
- badging: name='io.github.arnauddupuis.universalccrchecklist' versionCode='1' versionName='1.0.0', targetSdk 36, label 'CCR Checklist'.
- permissions: diff with k14-verify/2-permissions.log (package 13) empty; INTERNET count 0.
- apksigner exit 0: CN=Android Debug, SHA-256 a95198205ad999f7f152e50013bcd07cbb1efb7cbac7ed6619cf1293dfdbd6c2 (same).
- Copy <scratch>/universal-ccr-checklist-trip-6c70fbd.apk sha256 0cd1020a...539c (same).
- Package before ffbd3da sha256 9451194c...7c99 (as expected).

## Device
- Instance a78849bb-3d3c-42c2-b78f-8c71c252bfd7 "k15-verify", --max-run-duration 120, ONLINE, adb localhost:40219. Android 16 fingerprint google/cloud_arm/cloud_arm:16/BP2A.250605.031.A3/3812:user/release-keys,p1, 570x1230. min_futurity=+5s0ms.

## 3. Package before (ffbd3da), then the new one over it
- adb install ffbd3da: "Success". Disclaimer accepted. Unit "Invented K15 Unit" (Sidewinder), 3 galvanic cells, no dates. Checklist started, Metric, location "Invented Reef". Step 26 "Allow notifications" -> ALLOW (POST_NOTIFICATIONS granted=true USER_SET); appops SCHEDULE_EXACT_ALARM allow (exit 0); home + launcher intent: notice "The phone will alert at the end of a timer, also when it is locked or the application is in the background."
- THE FAULT, package before:
  - OLD-1: touch 22:53:38.61; moment 22:54:39.000; front 22:54:38.362 (0.648 s before; aimed 0.8, adb latency); alarm_cancelled 22:54:38.521/.527; alarms listed again origWhen 22:54:39.000 but whenElapsed +4.585 s ahead at 22:54:38.947 (= 22:54:43.53); POSTED 22:54:43.545 = 4.545 s LATE (summary 43.536 first). Own group, no SILENT, keys = 2000100026, ALARM vib 22:54:44.449, player piid:79 22:54:44.463. ALERTED LATE.
  - OLD-2 (latency corrected): touch 22:54:57.51; moment 22:55:58.000; front 22:55:57.219 (0.788 s before); alarm_cancelled 22:55:57.407/.409; alarms again whenElapsed +4.62 s at 22:55:57.791 (= 22:56:02.41); POSTED 22:56:02.424 = 4.424 s LATE. Own group, no SILENT, keys = it, ALARM vib 22:56:03.327, player piid:87 22:56:03.342. ALERTED LATE.
  - The timing sees the fault.
- adb install -r 6c70fbd at 22:56:27: 'Performing Streamed Install / Success'. Opened: disclaimer, Accept -> the run screen with 'Invented Reef' (run kept); SCHEDULE_EXACT_ALARM still allow, POST_NOTIFICATIONS still granted. Before the install: no pending timer alarm of the package (OLD-2 had rung).

## 4. The case in the new package, ten times (vcase.sh; runs/N-*)
Moment = origWhen of the pending alarm (child and summary, same). Front = the launcher intent (am start, "brought to the front"), after the home key right after the touch. Removal history of u0a120 at the end of the series lists only the four cancels of OLD-1/OLD-2 (22:54:38.521/.527, 22:55:57.407/.409): NO alarm_cancelled from 22:56 onwards. Alarm ids at the front = ids before (same Alarm{} and same whenElapsed) when read before the end.
| N | aimed | actual offset | moment | post | delay | alarm ids before -> read after front | removal | signs | verdict |
| N-1 | -3.0 | -3.000 | 22:59:13.000 | 22:59:13.004 | +0.004 | 8e02cf2,7fc19c0 -> same, whenElapsed 674087 unchanged | none | own group, AUTO_CANCEL, no SILENT, keys 26, ALARM vib 13.911, player piid:95 13.929 | ON TIME |
| N-2 | -2.0 | -2.005 | 23:00:23.000 | 23:00:23.003 | +0.003 | fd1cfad,d525673 -> same | none | same; vib 23.907, piid:103 | ON TIME |
| N-3 | -1.5 | -1.504 | 23:01:33.000 | 23:01:33.003 | +0.003 | 6f11612,f68f7e0 -> same | none | vib 33.908, piid:111 | ON TIME |
| N-4 | -1.0 | -1.000 | 23:02:43.000 | 23:02:43.003 | +0.003 | 8eadfeb,f9b4be1 -> same | none | vib 43.909, piid:119 | ON TIME |
| N-5 | -0.9 | -0.904 | 23:03:52.000 | 23:03:52.003 | +0.003 | 549d112,84baae0 -> same | none | vib 52.908, piid:127 | ON TIME |
| N-6 | -0.8 | -0.805 | 23:05:01.000 | 23:05:01.003 | +0.003 | 79b7f78,7418eb6 -> same | none | vib 01.908, piid:135 | ON TIME |
| N-7 | -0.7 | -0.700 | 23:06:10.000 | 23:06:10.002 | +0.002 | 7483e2f,da3ddc5 -> same | none | vib 10.910, piid:143 | ON TIME |
| N-8 | -0.6 | -0.602 | 23:07:19.000 | 23:07:19.003 | +0.003 | aafe5af,cea9145 -> same | none | vib 19.908, piid:151 | ON TIME |
| N-9 | -0.4 | -0.403 | 23:08:29.000 | 23:08:29.002 | +0.002 | 1156841,17cf327 -> (read after the end) | none | vib 29.906, piid:159 | ON TIME |
| N-10 | -0.2 | -0.205 | 23:09:39.000 | 23:09:39.003 | +0.003 | aae31f0,938f1ee -> (read after the end) | none | vib 39.911, piid:167 | ON TIME |
All: summary 2147483647 in g:ccr-group:timer-end, AUTO_CANCEL|GROUP_SUMMARY; 2 records; no Aggregate; topResumedActivity = MainActivity of the package.

## 5. What must still be set again
- 5(a) P5a, "Run again" on the ENDED timer (after N-10): before it, no pending timer alarm of the package (23:10:17). Touch 23:10:20.13 + home: a new pair 937dd63/5997219 at 23:11:21.000. Front at -0.801 s: no removal; POSTED 23:11:21.003 (+0.003), own group, no SILENT, keys 26, ALARM vib 23:11:21.909, player piid:175. RIGHT.
- 5(a') P5a2, a running timer has only "Stop" (no "Run again" while running). Run again 23:11:13 -> pair b42110a/c891798 at 23:12:33.000; Stop 23:11:44.12 ("Held 0:11 of 60 s." + critical warning) -> alarm_cancelled 23:11:44.114 and .118 (both, child and summary); "Run again" 23:11:48.66 -> new pair e14210c/796dc6a at 23:12:49.000, the 23:12:33 pair gone. Home 23:12:00; front at -0.802 s: no removal after 23:11:48; POSTED 23:12:49.004 (+0.004); nothing at the old moment 23:12:33 (one ALARM vib since the Run again: 23:12:49.909), player piid:183. RIGHT.
- 5(b) P5b, swiped from recents: pid 7963 before; touch 23:13:08.56 + home; pair 2619b6d/a5e6833 at 23:14:09.000; recents + swipe of the card (22/23-P5b pictures); pidof EMPTY at 23:13:17.25, stopped=false, the same pair still pending. Launcher intent at -20.001 s (am start -W: Status ok, TotalTime 301): the disclaimer (new process); Accept at ~23:13:53.8; pid 10029; alarm_cancelled 23:13:53.739/.742 and a new pair 5891e07/3979d5d at 23:14:09.000 (same whenElapsed 1570087): set again by the new process, as designed. POSTED 23:14:09.004 (+0.004); ONE ALARM vib since the touch (23:14:09.909), player piid:191; own group, no SILENT. RIGHT (alerted once, on time).
- 5(c) P5c, force-stop: touch 23:15:43.51 + home; pair 63f7e40/a595ebe at 23:16:44.000; "am force-stop" 23:15:46.52: pid empty, stopped=true, NO pending alarm of the package; Removal history: Reason=pi_cancelled 23:15:46.500/.501. Launcher intent at -20.01 s (Status ok, TotalTime 330): disclaimer; Accept 23:16:28.48; pid 10756; alarm_cancelled 23:16:28.407/.409 and a new pair e295387/c7e5a52 (new PendingIntents 87c8edd/1e87620) at 23:16:44.000. POSTED 23:16:44.004 (+0.004); ALARM vib 23:16:44.912, player piid:199; own group, no SILENT. RIGHT.
- 5(d) P5d, force-stop then open 2 s before: touch 23:18:23.05; pair at 23:19:24.000; force-stop 23:18:26.06 (pid empty; pi_cancelled 23:18:26.044 x2; none pending). Launcher intent at -2.000 s (TotalTime 338), Accept tapped 23:19:22.73; alarm_cancelled 23:19:22.776/.778, new pair 73da58/a3e2817, origWhen 23:19:24.000 but whenElapsed +4.234 s at 23:19:23.630 (= 23:19:27.86). POSTED 23:19:27.877 = 3.877 s LATE (5.10 s after the cancel); ALARM vib 23:19:28.782, player piid:207 23:19:28.795; own group, no SILENT, keys 26. ALERTED LATE (letter (c), known, not a fault of this round: the alert is not missing).
- Note: in 5(c) and 5(d), after a force-stop that left NO pending alarm, the Removal history still shows an alarm_cancelled pair at the Accept: some alarm of the package existed between the start of the process and the join. Probed in P5e.
- P5e (probe of the note): touch 23:21:17.46 + home, pair at 23:22:18.000; force-stop 23:21:20.46 (pi_cancelled x2, nothing pending); launcher intent, opened 23:21:22.25, LEFT ON THE DISCLAIMER: at 23:21:28.73 a new pair 2924815/7a18ab8 (new PIs 882491b/b00abf6) is ALREADY pending at 23:22:18.000, without any Accept. Accept 23:21:28.99 -> alarm_cancelled 23:21:29.018/.021 and pair 70dceda/e911e8 (same PIs, same whenElapsed 2059087). So a new process sets the alarm at its start, and the join after Accept cancels and sets it again (memory empty in a new process). End POSTED 23:22:18.004 (+0.004), ALARM vib 23:22:18.909, player piid:215. 
- P5f (the reviewer's point 3, extra): timer running (touch 23:28:44.02, pair 21a3b02/3617e50 at 23:29:45.000), pid 13071, home; Settings "Alarms & reminders" of the app (am start REQUEST_SCHEDULE_EXACT_ALARM), switch OFF 23:28:47.86: appops deny, PROCESS KILLED (pid empty), Removal history Reason=exact_alarm_permission_revoked 23:28:47.835 x2, nothing pending. Switch ON 23:28:50.63: allow, pid still empty, nothing pending. Launcher intent at -20.006 s, Accept 23:29:26.39: pid 13693, alarm_cancelled 23:29:26.433/.435, new pair d40c98d/1e79353 at 23:29:45.000 (whenElapsed 2506087 unchanged). POSTED 23:29:45.004 (+0.004), ALARM vib 23:29:45.908, player piid:231, own group, no SILENT. On this Android the revoke kills the process, so the per-process memory cannot survive it: the case the reviewer feared (alarm gone, same pid) did not occur. RIGHT.
- (An earlier try of P5f: the timer started 23:23:54 ended at 23:24:55 while the settings page was open, before I toggled anything: posted, player piid:223.)

## 6. The real sequence, in front (shade cleared 23:30:05, 0 records), each end left in the shade (runs/R-*)
- R-26: touch 23:31:37.31; alarms 23:32:38.000; POSTED 23:32:38.005; own group, AUTO_CANCEL/AUTO_CANCEL, no SILENT, summary 2147483647 same group; 2 records, no Aggregate; keys 2000100026; ALARM vib 23:32:38.915; player piid:239 23:32:38.931-40.908; RingtonePlayer player.start piid:239; shade "End of a timer" + "Alerted" bell. ALERTED.
- R-31 (26 in the shade): touch 23:33:30.62; alarms 23:36:31.000; POSTED 23:36:31.005; own group, no SILENT; 3 records, no Aggregate; keys 2000100031; ALARM vib 23:36:31.912; player piid:247 23:36:31.931-33.910; bell. ALERTED.
- R-34 (26, 31 in the shade): touch 23:36:56.55; alarms 23:41:57.000; POSTED 23:41:57.006; own group, no SILENT; 4 records, no Aggregate; keys 2000100034; ALARM vib 23:41:57.910; player piid:255 23:41:57.929-59.905; bell, 31 and 26 grouped below. ALERTED.
- LATE captures (~+10 s): unchanged (no SILENT, own group), keys back to null.

## 7. Instance stopped
- gmsaas instances stop a78849bb-3d3c-42c2-b78f-8c71c252bfd7 at 2026-12-10T23:42:25Z: exit 0; list after: only demo-android-16 RECYCLED (not ours, untouched).
- Checkout at the end: HEAD 6c70fbd, git status --short empty.
