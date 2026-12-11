# K17 verify: the package of round K17 on Android 16 (package 2042b0d, versionCode 1039)

Every value I typed in the application is INVENTED: the unit names, the location and the installation date. This device has no vibrator and no sound I can hear. Every verdict below comes from Android's own records: `dumpsys alarm` (the pending alarms and the "Removal history"), `dumpsys notification --noredact`, `vibrator_manager`, `audio` and logcat. I did not call the advisor tool, and I connected to no phone.

## Results to read first

1. **LATE: the end still comes late when a new process opens less than about 5 s before it. None was missing.** The brief expected these posts within 0.3 s; that is not met.

   | Case | Opened | Accept | Post |
   |---|---|---|---|
   | Force-stop | −4.797 s | −4.177 s | **+0.517 s late** |
   | Force-stop | −3.802 s | −3.158 s | **+1.620 s late** |
   | Force-stop | −2.791 s | −2.206 s | **+2.554 s late** |
   | Force-stop | −1.996 s | −1.372 s | **+3.399 s late** |
   | Force-stop | −1.795 s | −1.217 s | **+3.558 s late** |
   | Swipe | −3.797 s | −3.160 s | **+1.593 s late** |
   | Swipe | −2.802 s | −2.173 s | **+2.599 s late** |
   | Swipe | −1.803 s | −1.207 s | **+3.575 s late** |
   | Swipe, left on the disclaimer | −1.995 s | none | **+3.367 s late** |

   - **The K17 change works as built:** after Accept, the join cancelled nothing. There was no `alarm_cancelled`, and the alarm ids were the same before and after Accept, in all 12 openings of the new package.
   - **The lateness now comes from the alarm set at the START of the process, before Accept.** Android puts that alarm 4.75 to 4.99 s after the moment it is set (`min_futurity=+5s0ms`).
     - After a force-stop, Android sends BOOT_COMPLETED to the package (`receiversSize:1`) about 0.1 s after each opening. The pair is then pending, with new PendingIntents, before Dart has started. This is most likely the plugin's boot receiver.
     - After a swipe, there is no BOOT_COMPLETED. The pair was still pending at the exact moment, and at the opening it got new alarm ids with the same PendingIntents, pushed about 5 s ahead. That is K17's own setting again at the start.
   - **Compared with the package before**, for the same opening 2.0 s before the end after a force-stop: old +3.744 s, new +3.399 s.
   - **The swipe case left on the disclaimer (S-2n, +3.367 s)** is the cost the reviewer and the implementer predicted. The K15 report (P5b) did not time this case. I cannot say whether it was on time before.
2. **On time:**
   - Opened 20 s before the end, after a force-stop: +0.003 s. After a swipe: +0.005 s. One pair, no cancel.
   - The three returns to the front at −1.000, −0.704 and −0.397 s: +0.004, +0.003 and +0.014 s, with no cancel.
3. **The version code works.**
   - The new package has versionCode 1039.
   - Installed over 6c70fbd: "Success", and the data was kept.
   - **The older package over it was REFUSED:** `Failure [INSTALL_FAILED_VERSION_DOWNGRADE: Downgrade detected: Update version code 1 is older than current 1039]`.
   - The same version code installed again was accepted ("Success").
4. **Force-stopped during the timer, then opened 5 s after its end:** nothing at the moment. At the opening, the screen shows "Time reached: 1:00." at once. The full alert ("End of a timer" / "Step 26: 60 s reached.", sound and vibration records) came 10.120 s after the end, 5.1 s after the opening. The alarm had been set again with origWhen in the past, by the receiver at the launch.
5. **The real sequence 26, 31 and 34 in front:** each ALERTED, each end left in the shade. Step 31's notification stayed in the shade when the application came to the front 1 s after its end, and its player ran its full length (1.98 s).
6. **The package:**
   - the same permissions as package 14, and no INTERNET;
   - the same signer;
   - built by the script with exit 0;
   - the tree stayed clean.

## The checkout
- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_83b25fa4-37e-1
- **HEAD:** 2042b0d (2042b0de2dd00200ab96288c33ad7aea930802a4). `git status --short` was empty before the build, after the script, and at the end.

## Point 1: the build by the script
- **The command:** `tools/build-trip-package.sh /tmp/claude-1000/s/999080772659/scratchpad/k17-verify`, with Flutter's bin folder on PATH. **Exit 0.** Its output:
  ```
  Resolving dependencies... Got dependencies! (6 packages have newer versions incompatible with dependency constraints.)
  Running Gradle task 'assembleRelease'...                           45.2s
  ✓ Built build/app/outputs/flutter-apk/app-release.apk (70.1MB)
  commit: 2042b0de2dd00200ab96288c33ad7aea930802a4
  version code: 1039
  version name: the one of pubspec.yaml (version: 1.0.0+1)
  package: /tmp/claude-1000/s/999080772659/scratchpad/k17-verify/universal-ccr-checklist-trip-2042b0d.apk
  size: 70125575 bytes
  sha256: 76fd402f28031711fa5961375db000e9c1d694f61ef3d4666eb9fdae3fa12052
  ```
- **The package:** /tmp/claude-1000/s/999080772659/scratchpad/k17-verify/universal-ccr-checklist-trip-2042b0d.apk
  - 70125575 bytes;
  - sha256 `76fd402f28031711fa5961375db000e9c1d694f61ef3d4666eb9fdae3fa12052`, the same as app-release.apk.
  - The reviewer's build of the same commit gave `697253fc…` with the same size, so the build is not byte-for-byte reproducible. I only note it.
- **`aapt2 dump badging`** (build-tools 36.0.0):
  - `versionCode='1039'`, equal to what the script printed, and greater than 1;
  - `versionName='1.0.0'`, minSdk 34, targetSdk 36, label 'CCR Checklist'.
- **`aapt2 dump permissions`:**
  - RECEIVE_BOOT_COMPLETED, SCHEDULE_EXACT_ALARM, VIBRATE and POST_NOTIFICATIONS;
  - the permission and the uses-permission `…DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`.
  - A `diff` with the permissions log of package 14 is empty, and `grep -c INTERNET` gives 0. **No difference.**
- **`apksigner verify --print-certs`:** exit 0. CN=Android Debug, SHA-256 `a95198205ad999f7f152e50013bcd07cbb1efb7cbac7ed6619cf1293dfdbd6c2`, the same digest as before.
- **The tree after the script:** `git status --short` is empty. The ignored `android/local.properties` holds `flutter.versionCode=1039`.

## The device
- **Instance:** 11a3cf10-c1a2-4362-a6b2-b99c84f954cb, named k17-verify, recipe dba512d7-021a-4f18-8fe5-38d4548dbcfb, `--max-run-duration 120`. There was one instance, so there is no fanout run id.
  - `gmsaas doctor` exited 0: "Authentication OK. Android SDK OK."
  - `instances start` exited 0, and `instances get` showed it ONLINE.
  - `adbconnect` gave localhost:41363.
  - `wm dismiss-keyguard` and `svc power stayon true` both exited 0.
- **Android:** 16, `google/cloud_arm/cloud_arm:16/BP2A.250605.031.A3/3812:user/release-keys,p1`, 570x1230. `dumpsys alarm` reads `min_futurity=+5s0ms`. The package uid is 10120.

## Point 2: the package before, then the new one over it, then the older one over the new one
- **The package before:** 6c70fbd, sha256 `0cd1020a…539c` as expected. `adb install`: "Performing Streamed Install / Success"; versionCode=1.
- **What I entered in it (all invented):**
  - the disclaimer accepted;
  - unit "Invented-K17-Unit-A" (Sidewinder) with 3 galvanic cells and no dates;
  - unit "Invented-K17-Unit-B" (Sidewinder). The model always has 3 positions, so I entered only cell 1: galvanic, installed 2026-12-11, the device's date.
- **Permissions:**
  - "Allow notifications" from unit B's notice, then ALLOW: POST_NOTIFICATIONS `granted=true`, USER_SET.
  - `appops set … SCHEDULE_EXACT_ALARM allow` exited 0.
- **Unit B's reminder** was pending: 2 RTC_WAKEUP alarms on 2027-11-11 09:00, window +1h (the reminder and its summary).
- **Home and back.** A checklist was started on unit A in Metric, location "Invented-K17-Reef". The step 26 notice read "The phone will alert at the end of a timer, also when it is locked or the application is in the background."
- **THE FAULT in the package before (OLD-1):**
  - step 26 started; moment 02:26:39.000;
  - `am force-stop` at 02:25:40.59: pid empty, `stopped=true`, nothing pending. Removal history: `pi_cancelled` ×4 at 02:25:40.616 (the timer pair and the reminder pair);
  - opened at 02:26:37.014 (−1.999 s). At 02:26:37.424, before Accept, a pair was already pending with origWhen 02:26:39.000 but `whenElapsed` +4.70 s. The reminder pair was there again too;
  - Accept at −1.322 s: `alarm_cancelled` at 02:26:37.719 and .727, then a new pair at +4.61 s;
  - **POSTED 02:26:42.744: 3.744 s LATE.** Own group, no SILENT, the keys name 26, an ALARM vibration at 43.649, player piid:79.
- **`adb install -r` of the new package:** "Performing Streamed Install / Success".
  - versionCode=1039, `stopped=false`.
  - The reminder pair stayed pending at 2027-11-11 09:00, with the same PendingIntents.
  - POST_NOTIFICATIONS was still granted, and SCHEDULE_EXACT_ALARM still allow.
  - Opened: the disclaimer, then Accept, then the run screen with "Invented-K17-Reef". Home read "Checklist in progress: Predive Checklist, Invented-K17-Unit-A, 2026-12-11".
  - Both units and their cells were kept.
- **THE OLDER PACKAGE OVER THE NEW ONE:** `adb install -r …/universal-ccr-checklist-trip-6c70fbd.apk` exited 1. Its whole answer:
  ```
  Performing Streamed Install
  adb: failed to install /home/arnaud/Code/universal-ccr-checklist/build/trip/universal-ccr-checklist-trip-6c70fbd.apk: Failure [INSTALL_FAILED_VERSION_DOWNGRADE: Downgrade detected: Update version code 1 is older than current 1039]
  ```
  - After it: `dumpsys package … | grep versionCode` gives `versionCode=1039 minSdk=34 targetSdk=36`.
  - The reminder was still pending, and the process still ran (pid 9072).
- **The same version code again:** `adb install -r` of the same package (1039 over 1039) gave "Success", and the run was still there afterwards.

## Points 3 and 4: one table
Definitions:
- **Opened** and **Accept** are offsets from the moment, in seconds.
- **Start set** is the pair seen pending right after the opening, before Accept.
- **Join** is what changed at Accept, read from the Removal history and the alarm ids.
- **Signs:** in every row, the child had its own group (`g:ccr-group:timer-end`) and the summary 2147483647 was in that same group. There was no SILENT and no Aggregate, the sound and vibrate keys named the step's id, there was an ALARM vibration entry (`ignored_unsupported`: the device has no vibrator) and a USAGE_ALARM player.

| Case | Opened / Accept | End | Post | Delay | Start set (before Accept) | Join | Signs | Verdict |
|---|---|---|---|---|---|---|---|---|
| OLD-1, package before, force-stop | −1.999 / −1.322 | 02:26:39.000 | 02:26:42.744 | +3.744 | pair set, whenElapsed +4.70 s | `alarm_cancelled` ×2, then set again at +4.61 s | all; vib 43.649, piid:79 | LATE (the fault, seen) |
| F-20, force-stop | −20.800 / −20.189 | 02:30:53.000 | 02:30:53.003 | +0.003 | pair (new PIs), exact moment | none, same ids | all; piid:87 | ON TIME |
| F-4, force-stop | −4.797 / −4.177 | 02:33:36.000 | 02:33:36.517 | +0.517 | pair, whenElapsed +4.911 s | none, same ids | all; piid:95 | LATE |
| F-3, force-stop | −3.802 / −3.158 | 02:36:10.000 | 02:36:11.620 | +1.620 | pair, +4.981 s | none | all; piid:103 | LATE |
| F-2, force-stop | −2.791 / −2.206 | 02:38:55.000 | 02:38:57.554 | +2.554 | pair, +4.964 s | none | all; piid:111 | LATE |
| F-2o, force-stop (like OLD-1) | −1.996 / −1.372 | 02:44:21.000 | 02:44:24.399 | +3.399 | pair, +4.977 s | none | all; piid:127 | LATE |
| F-1, force-stop | −1.795 / −1.217 | 02:41:31.000 | 02:41:34.558 | +3.558 | pair, +4.975 s | none | all; piid:119 | LATE |
| S-20, swipe (pid empty, `stopped=false`, pair still pending at the moment) | −20.799 / −20.196 | 02:57:51.000 | 02:57:51.005 | +0.005 | new ids, same PIs, exact moment | none | all; piid:167 | ON TIME |
| S-3, swipe | −3.797 / −3.160 | 02:47:05.000 | 02:47:06.593 | +1.593 | new ids, same PIs, +4.966 s | none | all; piid:135 | LATE |
| S-2, swipe | −2.802 / −2.173 | 02:49:45.000 | 02:49:47.599 | +2.599 | new ids, +4.982 s | none | all; piid:143 | LATE |
| S-1, swipe | −1.803 / −1.207 | 02:52:21.000 | 02:52:24.575 | +3.575 | new ids, +4.986 s | none | all; piid:151 | LATE |
| S-2n, swipe, left on the disclaimer | −1.995 / none | 02:55:06.000 | 02:55:09.367 | +3.367 | new ids, +4.980 s | (no join) | all; piid:159 | LATE |
| C+5, force-stop, opened after the end (3c) | +4.999 / +5.585 | 03:00:28.000 | 03:00:38.120 | +10.120 | pair with origWhen in the past, +4.751 s | none | all; piid:175 | LATE (no alert at the moment) |
| R-1.0, return to the front | −1.000 | 03:03:34.000 | 03:03:34.004 | +0.004 | (same process) same ids | none | all; piid:183 | ON TIME |
| R-0.7, return to the front | −0.704 | 03:04:44.000 | 03:04:44.003 | +0.003 | same ids | none | all; piid:191 | ON TIME |
| R-0.4, return to the front | −0.397 | 03:05:55.000 | 03:05:55.014 | +0.014 | (read only after the end) | none | all; piid:199 | ON TIME |

More details:
- **Force-stop:** every time, pid was empty and `stopped=true`, and the Removal history showed `pi_cancelled` ×4 (the timer pair and the reminder pair) with nothing pending. After the opening, logcat showed `BOOT_COMPLETED … receiversSize:1` about 0.1 s after `open_start`: at 02:23:20, 02:26:37, 02:30:32, 02:33:31, 02:36:06, 02:38:52, 02:41:29, 02:44:19 and 03:00:33. There was none at the openings after a swipe (02:49:42, 02:57:30).
- **In the new package, the delay follows a rule:** delay ≈ 5.35 − (how long before the end the application was opened), in seconds. That is the `min_futurity` of a set made about 0.35 s after the opening.
- **3(c), what a diver gets:** nothing at the moment of the end.
  - When he opens the application, he sees at once "Time reached: 1:00." and "Run the timer of step 26 again".
  - About 5 s after the opening (10.1 s after the end here) comes the full "End of a timer" / "Step 26: 60 s reached." notification. It has its sound and vibration records (ALARM vibration 03:00:39.027, player piid:175).
  - The alarm behind it was set at the launch with a moment already past. The reviewer reads that K17's start sets only moments after now, so this one is the receiver's.
- **In every row,** the application's run screen was shown after Accept, and topResumedActivity was the package's MainActivity.

## Point 5: the real sequence in front, each end left in the shade
The shade was cleared at 03:06:18 (0 records).

- **R-26:**
  - moment 03:08:20.000; posted 03:08:20.004;
  - summary in the same group, 2 records, no Aggregate, no SILENT;
  - keys named 2000100026; ALARM vibration 03:08:20.909; player piid:207 from 20.925 to 22.897; RingtonePlayer `player.start piid:207`;
  - the shade shows "End of a timer" with the "Alerted" icon and "Step 26: 60 s reached.".
  - **ALERTED.**
- **R-31** (26 still in the shade):
  - moment 03:12:09.000; posted 03:12:09.011;
  - 3 records, own group, no SILENT, no Aggregate;
  - keys named 31; ALARM vibration 12:09.915; player piid:215 from 09.928 to 11.927;
  - "Step 31: 3 min reached." with the "Alerted" icon.
  - **ALERTED.**
- **R-34** (26 and 31 still in the shade):
  - moment 03:17:39.000; posted 03:17:39.004;
  - 4 records, own group, no SILENT, no Aggregate;
  - keys named 34; ALARM vibration 17:39.909; player piid:223 from 39.925 to 41.916;
  - "Step 34: 5 min reached." with the "Alerted" icon, and 31 and 26 below.
  - **ALERTED.**
- **J-31** (a join right after an end):
  - step 31 run again, then home; moment 03:21:10.000; posted 03:21:10.009;
  - the application came to the front at 03:21:10.998 (+0.992 s);
  - the record 2000100031 with `when=03:21:10.009` was present at 11.19, 12.71, 14.27, 15.82, 17.37 and 18.91: it was not removed and not posted again;
  - player piid:231 ran from 10.931 to 12.909 (1.98 s, the same length as R-26, R-31 and R-34);
  - no `alarm_cancelled`; the keys named 31.
  - **STAYS, and its sound is not cut.**
- **After all the runs:** unit B's reminder pair (2027-11-11 09:00) was still pending, and no timer alarm was left.

## WHAT STILL LOOKS WRONG, IN THE ORDER A DIVER WOULD MIND
1. **When the application was not running (force-stopped or swiped away) and is opened less than about 5 s before an end, the alert still comes 0.5 to 3.6 s late.**
   - The later the opening, the later the alert. It always came, with all its signs.
   - Since K17 the join no longer adds anything. The delay now comes from the alarm set at the start of the process:
     - after a force-stop: the launch's BOOT_COMPLETED, most likely the plugin's receiver;
     - after a swipe: K17's own setting again, which replaces an alarm that was already right.
   - Like-for-like after a force-stop: 3.744 s before, 3.399 s now.
2. **The swipe case left on the disclaimer is now late:** opened 2 s before the end, +3.367 s. This is the cost both the reviewer ("Should be corrected" 1) and the implementer stated. I measured it; I did not measure the package before in this exact case.
3. **A force-stop during a timer that is opened after its end** gives nothing at the moment. At the opening the screen shows "Time reached" at once, and the full alert comes about 5 s later. This is the known limit of a force-stop.

## What I could not do, or did differently
- I cannot hear the sound, and there is no vibrator: the ALARM vibration entries read `ignored_unsupported`.
- **"Opened" was `am start -W` of MainActivity.** "Accept" was a tap at the button's place 0.6 to 0.65 s later. The accept offsets I got were about 0.17 to 0.21 s later than aimed (−20.19, −4.18, −3.16, −2.21, −1.22). Each row says both times.
- **For (b), the swipe:**
  - I timed the Accept at −3, −2 and −1 s, like (a); the openings were about 0.8 s earlier.
  - I also added S-2n (opened at −2 s, no Accept) and S-20.
- **I cannot tell whether the pair is set once or twice at a launch after a force-stop** (by the receiver, then by K17's start, with the same PendingIntent). A set that replaces another leaves no line in the Removal history.
- **Not tested** (not in my list): "Run again" and a change of language in a new process, and the exact-alarm switch turned off and on.
- **The checklist screen:** I looked at one picture of the disclaimer. The other screens I read from UI dumps; I did not look at the pictures.

## The instance
`gmsaas instances stop 11a3cf10-c1a2-4362-a6b2-b99c84f954cb` at 2026-12-11T03:21:37Z exited 0. `gmsaas instances list` after:
```
UUID                                  NAME             ADB SERIAL    STATE
------------------------------------  ---------------  ------------  --------
d2e32707-e1b8-4ed2-9606-9593fe0f6a9c  demo-android-16  0.0.0.0       RECYCLED
```
k17-verify is no longer listed. demo-android-16 is not ours, and I did not touch it.

## The checkout at the end
- HEAD 2042b0d; `git status --short` is empty.
- The build wrote only into paths that git ignores: `build/` and `android/local.properties` (`flutter.versionCode=1039`).
- I changed and committed nothing.

## Files
Everything is in /tmp/claude-1000/s/999080772659/scratchpad/k17-verify/ (125 MB, most of it the 70 MB package):
- results.md: the notes, updated after every run;
- runs/: the dumps of every run (OLD-1, F-*, S-*, C+5, R*, R-26/31/34, J-31), with the alarm, notification, vibrator, audio and logcat logs;
- the pictures;
- one log per command: 0-*, 1-build.log, 2-badging, 2-permissions and 2-apksigner logs, 3-install-old.log, 3-install-new.log, 3-install-older-over.log, 3-install-equal.log, 9-stop.log and 9-list-after.log.

## Questions for Arnaud
none
