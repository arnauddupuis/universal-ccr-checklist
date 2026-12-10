# K15 verify: the package of round K15 on Android 16 (package 6c70fbd)

Every value I typed in the application is INVENTED: the unit name, the location and the cell types. This device has no vibrator and no sound I can hear, so every verdict below comes from Android's own records: `dumpsys alarm` (pending alarms and "Removal history"), `dumpsys notification --noredact`, `vibrator_manager` and `audio`, plus logcat and the shade. I did not call the advisor tool, and I connected to no phone.

## Results to read first

1. **No late end in the new package.** I brought the application to the front 10 times, at 3.0 s to 0.2 s before the end. Every post came 0.002 to 0.004 s after the moment of the end. In none of them did "Removal history" show an `alarm_cancelled` of the package. Where I read the alarms before the end (N-1 to N-8), the alarm ids and `whenElapsed` were the same as before the return.
2. **My timing can see the fault.** In the package before (ffbd3da), the same case was late 2 times out of 2:
   - front 0.648 s before the end: posted 4.545 s late;
   - front 0.788 s before the end: posted 4.424 s late.
   - Each time, `alarm_cancelled` for the child and the summary came 0.16 to 0.19 s after the return.
3. **What must still be set again is still set again.** All five cases below alerted.
   - "Run again" on an ended timer: a new alarm for the new end; on time.
   - Stop, then "Run again": the old pair was cancelled and a new pair set; on time.
   - The app swiped from the recents, then opened 20 s before the end: set again once; on time.
   - A force-stop, then the app opened 20 s before the end: set again; on time.
   - A force-stop, then the app opened 2 s before the end: **3.877 s late, not missing.** This is the known letter (c), not a fault of this round.
4. **The reviewer's point 3 (exact alarms taken away and given back):**
   - On this Android, turning "Alarms & reminders" OFF in Settings KILLED the process. Android removed the alarms with `Reason=exact_alarm_permission_revoked`.
   - After the switch was back ON and the app was opened again, a new process set the alarm again, and the end alerted on time.
   - So the feared case (the alarm gone and the same pid) did not happen here.
5. **The real sequence in front:** steps 26, 31 and 34, each end left in the shade, all ALERTED. Each was in its own group, with no SILENT, the keys naming it, an ALARM vibration, a player and the bell.
6. **The package:**
   - same permissions as package 13, and no INTERNET;
   - same signer;
   - `adb install -r` over ffbd3da: "Success", and the run was kept.

## The checkout
- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_bb2254ae-060-1
- **HEAD:** 6c70fbd (6c70fbdbe4e9d92d780580cf6b2c279947a9cbef). `git status --short` was empty before and after.

## Point 1: before the build (D70 a)
- `python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen` exited 0.
- `cmp` with assets/checklists/ exited 0 for app-texts.json, cell-types.json and sidewinder.json. The build was allowed.

## Point 2: the package
- **Build:** `flutter build apk --release` exited 0. Last lines: "Running Gradle task 'assembleRelease'... 49.5s" and "✓ Built build/app/outputs/flutter-apk/app-release.apk (70.1MB)".
- **Copy:** /tmp/claude-1000/s/999080772659/scratchpad/k15-verify/universal-ccr-checklist-trip-6c70fbd.apk
  - 70125571 bytes;
  - sha256 `0cd1020a813b4f07bea4e138b8f599d5fa6d8b84c59d4a5a04593f221cc3539c`, the same as app-release.apk.
- **Badging** (`aapt2 dump badging`, build-tools 36.0.0):
  - `name='io.github.arnauddupuis.universalccrchecklist' versionCode='1' versionName='1.0.0'`;
  - minSdk 34, targetSdk 36, label 'CCR Checklist'.
- **Permissions** (`aapt2 dump permissions`):
  - RECEIVE_BOOT_COMPLETED, SCHEDULE_EXACT_ALARM, VIBRATE and POST_NOTIFICATIONS;
  - the permission and the uses-permission `…DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`.
  - A `diff` with the permissions log of package 13 is empty, and `grep -c INTERNET` gives 0.
- **Signer:** `apksigner verify --print-certs` exited 0. CN=Android Debug, SHA-256 `a95198205ad999f7f152e50013bcd07cbb1efb7cbac7ed6619cf1293dfdbd6c2`, the same digest as before.

## The device
- **Instance:** a78849bb-3d3c-42c2-b78f-8c71c252bfd7, named k15-verify, recipe dba512d7-021a-4f18-8fe5-38d4548dbcfb, `--max-run-duration 120`. There was one instance, so no fanout run id.
  - `gmsaas doctor` exited 0: "Authentication OK. Android SDK OK."
  - `instances start` exited 0, and `instances get` showed it ONLINE.
  - `adbconnect` gave localhost:40219.
  - I ran `wm dismiss-keyguard` and `svc power stayon true`.
- **Android:** 16, 570x1230. Fingerprint `google/cloud_arm/cloud_arm:16/BP2A.250605.031.A3/3812:user/release-keys,p1`.
- **Alarm settings:** `dumpsys alarm` reads `min_futurity=+5s0ms`.

## Point 3: the package before, then the new one over it
- **The package before:** /home/arnaud/Code/universal-ccr-checklist/build/trip/universal-ccr-checklist-trip-ffbd3da.apk, sha256 `9451194c3a6da972504510fa9da6fc9cf903cd51841032b3be6c3e84428a7c99`, as expected. Install: "Success".
- **What I entered in it:**
  - the disclaimer accepted;
  - unit "Invented K15 Unit" (Sidewinder) with 3 galvanic cells and no dates;
  - a checklist started in Metric, location "Invented Reef".
- **Permissions:**
  - "Allow notifications" from step 26, then ALLOW: `granted=true`, USER_SET.
  - `appops set … SCHEDULE_EXACT_ALARM allow` exited 0.
  - After home and back, the notice read "The phone will alert at the end of a timer, also when it is locked or the application is in the background."
- **THE FAULT in the package before** (step 26, the home key right after the touch, then the launcher intent):
  - **OLD-1:**
    - moment 22:54:39.000; front 22:54:38.362, 0.648 s before (I aimed at 0.8 s; the adb latency was then corrected);
    - `alarm_cancelled` at 22:54:38.521 and .527;
    - the pair was listed again with origWhen 22:54:39.000 but `whenElapsed` +4.585 s;
    - **POSTED 22:54:43.545, 4.545 s late.**
  - **OLD-2:**
    - moment 22:55:58.000; front 22:55:57.219, 0.788 s before;
    - `alarm_cancelled` at 22:55:57.407 and .409;
    - `whenElapsed` +4.62 s;
    - **POSTED 22:56:02.424, 4.424 s late.**
  - Both still alerted: own group, no SILENT, the keys named 26, an ALARM vibration and a player (piid:79 and piid:87).
- **The new package over it:** `adb install -r` at 22:56:27 gave "Performing Streamed Install / Success".
  - Opened: the disclaimer, then Accept, then the run screen with "Invented Reef". **The run was kept.** I did not open the unit's own screen.
  - SCHEDULE_EXACT_ALARM was still allow, and POST_NOTIFICATIONS still granted.

## Point 4: the case in the new package, ten times
Definitions:
- **Moment:** the origWhen of the pending pair (the child and the summary 2147483647).
- **Front:** `am start -a MAIN -c LAUNCHER`, which brought the task to the front.
- **Cancel:** the Removal history of u0a120, read after the end. Over the whole series it holds only the 4 cancels of OLD-1 and OLD-2; there is none after 22:56.
- **Signs:** in every row, the child was `AUTO_CANCEL`/`AUTO_CANCEL` in `…|g:ccr-group:timer-end`, with no SILENT. The summary was in the same group (`AUTO_CANCEL|GROUP_SUMMARY`), there were 2 records, and no Aggregate. The sound and vibrate keys named 2000100026. There was an ALARM entry in vibrator_manager and a USAGE_ALARM player.

| Run | Aimed | Offset got | Moment | Post | Delay | Alarm ids before → read after the front | Cancel | ALARM vib / player | Verdict |
|---|---|---|---|---|---|---|---|---|---|
| N-1 | −3.0 | −3.000 | 22:59:13.000 | 22:59:13.004 | +0.004 | 8e02cf2, 7fc19c0 → same, whenElapsed 674087 unchanged | none | 13.911 / piid:95 | ON TIME |
| N-2 | −2.0 | −2.005 | 23:00:23.000 | 23:00:23.003 | +0.003 | fd1cfad, d525673 → same | none | 23.907 / piid:103 | ON TIME |
| N-3 | −1.5 | −1.504 | 23:01:33.000 | 23:01:33.003 | +0.003 | 6f11612, f68f7e0 → same | none | 33.908 / piid:111 | ON TIME |
| N-4 | −1.0 | −1.000 | 23:02:43.000 | 23:02:43.003 | +0.003 | 8eadfeb, f9b4be1 → same | none | 43.909 / piid:119 | ON TIME |
| N-5 | −0.9 | −0.904 | 23:03:52.000 | 23:03:52.003 | +0.003 | 549d112, 84baae0 → same | none | 52.908 / piid:127 | ON TIME |
| N-6 | −0.8 | −0.805 | 23:05:01.000 | 23:05:01.003 | +0.003 | 79b7f78, 7418eb6 → same | none | 01.908 / piid:135 | ON TIME |
| N-7 | −0.7 | −0.700 | 23:06:10.000 | 23:06:10.002 | +0.002 | 7483e2f, da3ddc5 → same | none | 10.910 / piid:143 | ON TIME |
| N-8 | −0.6 | −0.602 | 23:07:19.000 | 23:07:19.003 | +0.003 | aafe5af, cea9145 → same | none | 19.908 / piid:151 | ON TIME |
| N-9 | −0.4 | −0.403 | 23:08:29.000 | 23:08:29.002 | +0.002 | 1156841, 17cf327 → read only after the end | none | 29.906 / piid:159 | ON TIME |
| N-10 | −0.2 | −0.205 | 23:09:39.000 | 23:09:39.003 | +0.003 | aae31f0, 938f1ee → read only after the end | none | 39.911 / piid:167 | ON TIME |

`topResumedActivity` was the package's MainActivity after each return.

## Point 5: what must still be set again
- **(a) "Run again" on the ended timer (P5a): right.**
  - Before the touch, no timer alarm of the package was pending.
  - Touch at 23:10:20.13, then home: a new pair 937dd63/5997219 at 23:11:21.000.
  - Front at −0.801 s: no cancel.
  - Posted 23:11:21.003 (+0.003); ALARM vibration 23:11:21.909, player piid:175.
- **(a′) Stop, then "Run again" (P5a2): right.** A running timer offers only "Stop".
  - The pair b42110a/c891798 was set for 23:12:33.000.
  - Stop at 23:11:44.12: the screen read "Held 0:11 of 60 s." with the critical warning. `alarm_cancelled` came at 23:11:44.114 and .118, for the child and the summary.
  - "Run again" at 23:11:48.66: a new pair e14210c/796dc6a at 23:12:49.000; the 23:12:33 pair was gone.
  - Front at −0.802 s: no cancel.
  - Posted 23:12:49.004 (+0.004).
  - Nothing came at the old moment: there was one ALARM vibration since the Run again, at 23:12:49.909.
- **(b) Swiped from the recents (P5b): right.**
  - Touch at 23:13:08.56; the pair 2619b6d/a5e6833 was set for 23:14:09.000.
  - After the swipe: `pidof` empty at 23:13:17.25, `stopped=false`, and the same pair still pending.
  - Launcher intent at −20.001 s: the disclaimer; Accept at about 23:13:53.8; new pid 10029.
  - `alarm_cancelled` at 23:13:53.739 and .742, then a new pair at the same moment. The new process sets it again.
  - Posted 23:14:09.004 (+0.004), with one ALARM vibration (23:14:09.909) and player piid:191: it alerted once.
- **(c) Force-stop, then opened 20 s before the end (P5c): right.**
  - The pair 63f7e40/a595ebe was set for 23:16:44.000.
  - `am force-stop` at 23:15:46.52: `pidof` empty, `stopped=true`, **no pending alarm of the package**. Removal history: `Reason=pi_cancelled` at 23:15:46.500 and .501.
  - Opened at −20.01 s; Accept at 23:16:28.48.
  - `alarm_cancelled` at 23:16:28.407 and .409, then a new pair e295387/c7e5a52 at 23:16:44.000.
  - Posted 23:16:44.004 (+0.004); ALARM vibration 23:16:44.912, player piid:199.
- **(d) Force-stop, then opened 2 s before the end (P5d): late, not missing.**
  - Moment 23:19:24.000. After the force-stop, nothing was pending.
  - Opened at −2.000 s; Accept tapped at 23:19:22.73.
  - `alarm_cancelled` at 23:19:22.776 and .778, then a new pair with `whenElapsed` +4.234 s at 23:19:23.63.
  - **Posted 23:19:27.877, 3.877 s late** (5.10 s after the cancel); ALARM vibration 23:19:28.782, player piid:207.
  - This is letter (c), already known; the alert is not missing.
- **(e) What a new process does at its start (P5e, added to explain c and d):**
  - Force-stop at 23:21:20.46; nothing pending.
  - Opened, and LEFT ON THE DISCLAIMER: at 23:21:28.73 a new pair 2924815/7a18ab8 was already pending at the right moment, before any Accept.
  - At Accept (23:21:28.99), the join cancelled and set it again (`alarm_cancelled` at 23:21:29.018 and .021, same `whenElapsed`).
  - Posted 23:22:18.004 (+0.004).
  - I do not know which code sets the alarm at the start of the process; I did not read the code.
- **(f) The reviewer's point 3, exact alarms OFF then ON (P5f): right.**
  - Timer running: pair 21a3b02/3617e50 for 23:29:45.000, pid 13071, then home.
  - In Settings, "Alarms & reminders" of the app switched OFF at 23:28:47.86:
    - appops `deny`;
    - **the process was killed** (`pidof` empty);
    - Removal history `Reason=exact_alarm_permission_revoked` at 23:28:47.835, twice;
    - nothing pending.
  - Switched ON at 23:28:50.63: `allow`; the pid was still empty and nothing was pending.
  - Opened at −20.006 s; Accept at 23:29:26.39; new pid 13693.
  - `alarm_cancelled` at 23:29:26.433 and .435, then a new pair d40c98d/1e79353 at 23:29:45.000.
  - Posted 23:29:45.004 (+0.004); ALARM vibration 23:29:45.908, player piid:231.
- I did not test a change of language while a timer runs (the reviewer's point 4); it was not in my list.

## Point 6: the real sequence in front, each end left in the shade: right
- **Shade:** cleared at 23:30:05 (0 records).
- **R-26:**
  - touch at 23:31:37.31; posted 23:32:38.005 (moment 23:32:38.000);
  - own group, no SILENT, summary in the same group, 2 records, no Aggregate;
  - keys named 26; ALARM vibration 23:32:38.915; player piid:239 from 38.931 to 40.908; RingtonePlayer `player.start piid:239`;
  - the shade shows "End of a timer" with the "Alerted" bell.
  - **ALERTED.**
- **R-31** (26 still in the shade):
  - posted 23:36:31.005 (moment 23:36:31.000);
  - own group, no SILENT, 3 records, no Aggregate;
  - keys named 31; ALARM vibration 23:36:31.912; player piid:247;
  - the bell.
  - **ALERTED.**
- **R-34** (26 and 31 still in the shade):
  - posted 23:41:57.006 (moment 23:41:57.000);
  - own group, no SILENT, 4 records, no Aggregate;
  - keys named 34; ALARM vibration 23:41:57.910; player piid:255;
  - the bell, with 31 and 26 grouped below.
  - **ALERTED.**
- About 10 s after each post, nothing had changed: still no SILENT and still in its own group.

## WHAT STILL LOOKS WRONG, IN THE ORDER A DIVER WOULD MIND
1. **When the process was not running and the application is opened just before an end, the alert still comes up to about 5 s late.** Not running means swiped, force-stopped, killed by Android, or after the "Alarms & reminders" switch was toggled.
   - Measured once: 3.877 s late when opened 2 s before the end.
   - It still alerts. It is letter (c), not touched by this round.
   - A new process sets the alarm at its start, and the join after Accept cancels and sets it again (P5e). With `min_futurity=+5s0ms`, the alarm then comes 5 s after that call.
2. Remark only: a Stop of the only running timer cancelled both alarms, the child and the summary (P5a2). In package 13 (V5), a Stop on one of two timers left the summary alarm pending. I did not compare the two cases further.

## What I could not do, or did differently
- I cannot hear the sound, and there is no vibrator: the ALARM entries read "ignored_unsupported".
- OLD-1 hit 0.648 s, outside the asked 0.7 to 0.9 s, because of the adb latency. I corrected the script and repeated it as OLD-2 (0.788 s). Both are reported.
- "From the launcher" was the launcher intent (`am start`), not a tap on an icon.
- After every new process, the disclaimer had to be accepted, so the join ran only at Accept. I tapped Accept about 1 to 4 s after the start.
- The first try of P5f missed its timer, which ended while the settings page was open; that end alerted (player piid:223). I redid it.
- I did not test a change of language while a timer runs.
- I did not look at the pictures of point 6; I read the shade from the UI dumps.

## The instance
`gmsaas instances stop a78849bb-3d3c-42c2-b78f-8c71c252bfd7` at 2026-12-10T23:42:25Z exited 0. `gmsaas instances list` after:
```
UUID                                  NAME             ADB SERIAL    STATE
------------------------------------  ---------------  ------------  --------
d2e32707-e1b8-4ed2-9606-9593fe0f6a9c  demo-android-16  0.0.0.0       RECYCLED
```
k15-verify is no longer listed. demo-android-16 is not ours, and I did not touch it.

## The checkout at the end
- HEAD 6c70fbd; `git status --short` is empty.
- The build wrote only into ignored paths (build/, .dart_tool/).
- I changed and committed nothing.

## Files
Everything is in /tmp/claude-1000/s/999080772659/scratchpad/k15-verify/ (126 MB, most of it the 70 MB package copy):
- results.md: the notes, updated after every run;
- runs/: the dumps of every run (OLD-*, N-*, P5*, R-*), with the alarm, notification, vibrator, audio and logcat logs;
- the pictures (01 to 28);
- gen/: the generated checklist files;
- one log per command (0-*, 1-*, 2-*, 3-*, 9-*).

## Questions for Arnaud
none
