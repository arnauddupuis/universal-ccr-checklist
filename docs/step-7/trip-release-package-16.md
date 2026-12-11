# K17b verify: the package of round K17b on Android 16 (package e231f67, versionCode 1041)

Every value I typed in the application is INVENTED: the unit name, the location, and the cells (three galvanic cells, no dates). The device has no vibrator and no sound I can hear. Every verdict comes from Android's own records: `dumpsys alarm` (the pending alarms, their ids, and the "Removal history"), `dumpsys notification --noredact`, `vibrator_manager`, `audio` and logcat. I did not call the advisor tool. I connected to no phone, and I changed no code.

## Results to read first
1. **Nothing was MISSING, and no case expected ON TIME came late.** S-D, L-20/2 and F-20 were each run twice, and each was on time within 0.014 s.
2. **S-D, the case K17 made worse, is fixed.** The application was swiped away, opened 2 s before the end and left on the disclaimer. The posts came at +0.004 s and +0.014 s. The alarm ids were the SAME before the opening, at the opening and 1.3 s after it. Nothing was set again at the start. Under K17 this case was +3.367 s late.
3. **What the reviewer predicted now happens.**
   - An alarm still pending less than 10 s ahead is left alone at the start (S-D, S-8, and the near timer of TWO).
   - An alarm more than 10 s ahead is set again at the start, with new ids and the same PendingIntents, at the exact moment (L-20/2, S-12, and the far timer of TWO). After that the join cancels nothing.
4. **The known limit is still there: late, never missing.** These cases are late by 3.1 to 3.9 s:
   - opened about 2 s before the end with "Accept" at once, after a swipe (S-A: +3.676 and +3.874 s) or after a force-stop (F-2: +3.625 and +3.797 s);
   - force-stopped, opened 2 s before the end and left on the disclaimer (F-2n: +3.138 s);
   - the cost of the margin: swiped, opened 8 s before the end, "Accept" 2 s before it (S-8: +3.177 s).

   In each of these the join cancels the alarm and sets it again (`alarm_cancelled` ×2), or the boot receiver sets it, less than 5 s ahead (`min_futurity=+5s0ms`). Each one came, once, with all its signs.
5. **The version code works.** The new package has versionCode 1041 (greater than 1039). Installed over 6c70fbd it gave "Success" and kept the data. Android REFUSED the older package over it: `INSTALL_FAILED_VERSION_DOWNGRADE … Update version code 1 is older than current 1041`.
6. **The other checks:**
   - The returns to the front at −0.791 s and −0.401 s were on time (+0.003 s, +0.005 s), and nothing was cancelled.
   - In the real sequence 26, 31 and 34 in front, each end ALERTED.
   - The package has the same permissions, no INTERNET, and the same signer.
   - The tree stayed clean.

## The checkout
- **Path:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_83b25fa4-37e-1
- **Branch:** worktree-wf_83b25fa4-37e-1
- **HEAD:** e231f67 (e231f6714b7a098c5eee4c189c2ae404dbc895ad)
- `git status --short` was empty before the build, after the script and at the end.

## Point 1: the build by the script
- **The command:** `tools/build-trip-package.sh /tmp/claude-1000/s/999080772659/scratchpad/k17b-verify`, with Flutter's bin folder on PATH. **Exit 0.** Its output, with the lines of the packages that have newer versions left out:
  ```
  Resolving dependencies...
  Downloading packages...
  Got dependencies!
  6 packages have newer versions incompatible with dependency constraints.
  Running Gradle task 'assembleRelease'...
  Font asset "MaterialIcons-Regular.otf" was tree-shaken, reducing it from 1645184 to 3776 bytes (99.8% reduction). ...
  Running Gradle task 'assembleRelease'...                           40.2s
  ✓ Built build/app/outputs/flutter-apk/app-release.apk (70.1MB)
  commit: e231f6714b7a098c5eee4c189c2ae404dbc895ad
  version code: 1041
  version name: the one of pubspec.yaml (version: 1.0.0+1)
  package: /tmp/claude-1000/s/999080772659/scratchpad/k17b-verify/universal-ccr-checklist-trip-e231f67.apk
  size: 70125575 bytes
  sha256: 3a9510fe75af70b172af22f2e8663d2f7df28cfd12b06896d7ffab290d36541f
  ```
- **The package:** /tmp/claude-1000/s/999080772659/scratchpad/k17b-verify/universal-ccr-checklist-trip-e231f67.apk
  - 70125575 bytes;
  - sha256 `3a9510fe75af70b172af22f2e8663d2f7df28cfd12b06896d7ffab290d36541f`, the same as the worktree's build/app/outputs/flutter-apk/app-release.apk.
- **`aapt2 dump badging`** (build-tools 36.0.0):
  - `versionCode='1041'`, the code the script printed, and greater than 1039;
  - `versionName='1.0.0'`; minSdk 34, targetSdk 36; label 'CCR Checklist'.
- **`aapt2 dump permissions`:**
  - RECEIVE_BOOT_COMPLETED, SCHEDULE_EXACT_ALARM, VIBRATE and POST_NOTIFICATIONS;
  - the permission and the uses-permission `…DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`.
  - The `diff` with the K17 package's permissions log is empty, and `grep -c INTERNET` gives 0. This is the same list as in trip-release-package-15.md.
- **`apksigner verify --print-certs`:** exit 0. CN=Android Debug, SHA-256 `a95198205ad999f7f152e50013bcd07cbb1efb7cbac7ed6619cf1293dfdbd6c2`, the same digest as before.
- **The tree after the script:** `git status --short` is empty. The ignored `android/local.properties` now holds `flutter.versionCode=1041`.

## The device
- **Instance:** 554ffd95-c2ef-4dde-9466-7da3322a38d6, named k17b-verify, recipe dba512d7-021a-4f18-8fe5-38d4548dbcfb, `--max-run-duration 120`. There was one instance, so there is no fanout run id.
  - `gmsaas doctor` exited 0: "Authentication OK. Android SDK OK."
  - `instances start` exited 0, and `gmsaas instances list` showed it ONLINE.
  - `adbconnect` gave localhost:36763.
  - `wm dismiss-keyguard` and `svc power stayon true` both exited 0.
- **Android:** 16, `google/cloud_arm/cloud_arm:16/BP2A.250605.031.A3/3812:user/release-keys,p1`, 570x1230. `dumpsys alarm` reads `min_futurity=+5s0ms`. The package uid is 10120.

## Point 2: the package before, the new one over it, then the older one over the new one
- **The package before:** 6c70fbd, sha256 `0cd1020a813b4f07bea4e138b8f599d5fa6d8b84c59d4a5a04593f221cc3539c`, as expected. `adb install`: "Performing Streamed Install / Success"; versionCode=1.
- **The set-up (invented values):**
  - the disclaimer accepted;
  - unit "Invented-K17b-Unit-A" (Sidewinder) with 3 galvanic cells and no dates;
  - a checklist started on it in Metric, location "Invented-K17b-Reef".
- **Permissions:**
  - "Allow notifications" from the notice of step 26, then ALLOW: POST_NOTIFICATIONS `granted=true`, USER_SET.
  - `appops set … SCHEDULE_EXACT_ALARM allow` exited 0.
  - I left with Home and came back. The notice of step 26 then read "The phone will alert at the end of a timer, also when it is locked or the application is in the background."
- **`adb install -r` of the new package:** "Performing Streamed Install / Success".
  - versionCode=1041, `stopped=false`. POST_NOTIFICATIONS was still granted, and SCHEDULE_EXACT_ALARM still allow.
  - When opened, it showed the disclaimer. After Accept it showed the run with "Invented-K17b-Reef".
  - Home read "Checklist in progress: Predive Checklist, Invented-K17b-Unit-A, 2026-12-11", with the unit and its 3 galvanic cells. **The unit and the run were kept.**
- **THE OLDER PACKAGE OVER THE NEW ONE:** `adb install -r …/universal-ccr-checklist-trip-6c70fbd.apk` exited 1. Its whole answer:
  ```
  Performing Streamed Install
  adb: failed to install /home/arnaud/Code/universal-ccr-checklist/build/trip/universal-ccr-checklist-trip-6c70fbd.apk: Failure [INSTALL_FAILED_VERSION_DOWNGRADE: Downgrade detected: Update version code 1 is older than current 1041]
  ```
  After it the version code was still 1041, and the process was still running (pid 7667).

## Points 3 and 4: one table
**How to read it:**
- **Opened** and **Accept** are offsets from the moment of the end, in seconds. "Opened" is `am start -W` of MainActivity; "Accept" is a tap on the button.
- **Ids before** were read after the swipe or force-stop and before the opening.
- **Ids at the opening / before Accept** were read about 0.35 s after the opening; for L-20/2 also 1 s before Accept; for the "no Accept" rows also about 1.3 s after the opening.
- **Ids after** were read 0.4 s after Accept.
- Every post was the single record 2000100026, in its own group `g:ccr-group:timer-end`, with the summary 2147483647 in the same group.
- **The signs, the same in every row:** no SILENT, no Aggregate; an ALARM vibration entry (`ignored_unsupported`: no vibrator); a USAGE_ALARM player started about 0.9 s after the post; the topResumedActivity was MainActivity.

| Case | Opened / Accept | End | Post | Delay | Ids before | Ids at the opening / before Accept | At Accept: cancelled, set | Verdict | Expected? |
|---|---|---|---|---|---|---|---|---|---|
| S-D1, swipe, left on the disclaimer | −2.004 / none | 04:10:02.000 | 04:10:02.004 | +0.004 | c89fc36/29220d (exact) | SAME c89fc36/29220d (exact), also at −0.735 | none (no Accept); no REMOVED | ON TIME | yes |
| S-D2, swipe, left on the disclaimer | −1.995 / none | 04:12:42.000 | 04:12:42.014 | +0.014 | 50fc3eb/3e4cfe1 | SAME, also at −0.675 | none; no REMOVED | ON TIME | yes |
| S-A1, swipe, Accept at once | −1.996 / −1.376 | 04:15:19.000 | 04:15:22.676 | +3.676 | 73d3c9f/d0f99b5 | SAME | `alarm_cancelled` ×2 (17.654/.658); new ad6cded/7d11eb3 at +4.60 s | LATE | yes (known limit; not missing) |
| S-A2, swipe, Accept at once | −2.004 / −1.246 | 04:17:59.000 | 04:18:02.874 | +3.874 | 58fe7b5/7cf01bb | SAME | `alarm_cancelled` ×2; new c07f875/2a1607b at +4.62 s | LATE | yes (known limit) |
| L-1, swipe, open −20, Accept −2 | −19.944 / −1.986 | 04:20:39.000 | 04:20:39.005 | +0.005 | d09bb4d/8403b13 | NEW 88b35ff/ccea215 (same PIs, exact) = before Accept | nothing cancelled, same ids after | ON TIME | yes |
| L-2, swipe, open −20, Accept −2 | −19.946 / −1.997 | 04:23:14.000 | 04:23:14.011 | +0.011 | aa40d0c/a96a86a | at +0.34 s still old; before Accept NEW 1439f3e/79fb2ec (exact) | nothing cancelled, same ids after | ON TIME | yes |
| F-2a, force-stop, Accept at once | −1.990 / −1.418 | 04:25:51.000 | 04:25:54.625 | +3.625 | none (pi_cancelled ×2 at the force-stop) | fa7ebea/b3fcc51, NEW PIs, +4.756 s (BOOT_COMPLETED 49.123) | `alarm_cancelled` ×2; new 2af62a7/ad202fd at +4.60 s | LATE | yes (known limit, by 3.6 s) |
| F-2b, force-stop, Accept at once | −2.005 / −1.367 | 04:28:31.000 | 04:28:34.797 | +3.797 | none | 5456c9b/48ac576, NEW PIs, +4.694 s (BOOT_COMPLETED 29.113) | `alarm_cancelled` ×2; new 130015f/d7dcc75 at +4.71 s | LATE | yes (known limit, by 3.8 s) |
| F-20a, force-stop, Accept at once | −19.998 / −19.398 | 04:31:11.000 | 04:31:11.004 | +0.004 | none | a479213/e2b634e, NEW PIs, exact (BOOT_COMPLETED 51.113) | nothing cancelled, same ids | ON TIME | yes |
| F-20b, force-stop, Accept at once | −19.995 / −19.413 | 04:33:46.000 | 04:33:46.005 | +0.005 | none | 62a7c6c/729703b, exact (BOOT_COMPLETED 26.099) | nothing cancelled, same ids | ON TIME | yes |
| R-0.8, return to the front | −0.791 | 04:36:22.000 | 04:36:22.003 | +0.003 | f816aaa/daf1a38 | SAME (read at −0.209) | no REMOVED | ON TIME | yes |
| R-0.4, return to the front | −0.401 | 04:37:33.000 | 04:37:33.005 | +0.005 | 2b57585/1254c0b | (read after the end) | no REMOVED | ON TIME | yes |
| *Extra* F-2n, force-stop, left on the disclaimer (reviewer 3a) | −1.990 / none | 04:50:22.000 | 04:50:25.138 | +3.138 | none | c435c36/ba020d, NEW PIs, +4.752 s (BOOT_COMPLETED 20.127): the receiver's | none | LATE, present | yes (it came; only the boot receiver set it) |
| *Extra* S-8, swipe, open −8, Accept −2 (the cost of the margin) | −7.941 / −1.989 | 04:53:03.000 | 04:53:06.177 | +3.177 | db19e16/bb2984 | SAME at the opening and before Accept | `alarm_cancelled` ×2; new a072088/6a3e46 at +4.72 s | LATE | yes (the reviewer's "Should be corrected" 1) |
| *Extra* S-12, swipe, open −12, no Accept | −11.996 / none | 04:55:43.000 | 04:55:43.012 | +0.012 | 2976eec/60a8d4a | NEW ceac22f/8b401c5 (same PIs, exact) | none | ON TIME | yes |
| *Extra* TWO, swipe, two timers, opened 3.0 s before the end of 26 and 39 s before 31, left on the disclaimer | −3.002 / none | 26: 05:00:41.000; 31: 05:01:17.000 | 26: 05:00:41.004; 31: 05:01:17.003 | +0.004 / +0.003 | 26 + summary 86d3ad5/2d759db; 31 cd3af51 | 26 + summary SAME; 31 NEW a82d940 (same PI, exact) | none | ON TIME, each once | yes |

**The S-D swipes:** in every swipe row, after the swipe `pidof` was empty and `stopped=false`, and the pair was still pending at its exact moment.

**The force-stops:** in every force-stop row, after the force-stop `pidof` was empty and `stopped=true`, and the Removal history showed `pi_cancelled` ×2 with nothing pending. Logcat shows `BOOT_COMPLETED … receiversSize:1` about 0.1 s after each opening that followed a force-stop.

**TWO:** the `alarm_cancelled` at 04:59:40.819 came when step 26 was started in front, before the swipe: the summary moved to the earlier moment. Nothing was cancelled at or after the opening.

## Point 5: the real sequence in front, each end left in the shade
The shade was cleared at 04:37:47 (0 records).
- **R-26:**
  - moment 04:38:55.000, posted 04:38:55.014;
  - summary in the same group, 2 records, no Aggregate, no SILENT;
  - the sound and vibrate keys name 2000100026; ALARM vibration 04:38:55.919; player piid:167 from 55.933 to 57.901; RingtonePlayer `player.start piid:167`;
  - the shade shows "End of a timer" with the "Alerted" icon and "Step 26: 60 s reached.".
  - **ALERTED.**
- **R-31** (26 still in the shade):
  - moment 04:42:50.000, posted 04:42:50.006;
  - 3 records, no Aggregate, no SILENT;
  - the keys name 2000100031; ALARM vibration 04:42:50.911; player piid:175 from 50.927 to 52.912;
  - the shade shows "Step 31: 3 min reached." with "Alerted", and 26 below.
  - **ALERTED.**
- **R-34** (26 and 31 still in the shade):
  - moment 04:48:16.000, posted 04:48:16.003;
  - 4 records, no Aggregate, no SILENT;
  - the keys name 2000100034; ALARM vibration 04:48:16.908; player piid:183 from 16.924 to 18.898;
  - the shade shows "Step 34: 5 min reached." with "Alerted", and 31 and 26 below.
  - **ALERTED.**

## WHAT STILL LOOKS WRONG, IN THE ORDER A DIVER WOULD MIND
1. **An alert can still come 3 to 4 s late, though it never went missing.** This happens when the application was not running (swiped away or force-stopped), is opened in the last seconds before an end, and either "Accept" is touched less than about 5 s before the end or the phone had lost the alarm (force-stop). Measured here: S-A +3.676 and +3.874 s; F-2 +3.625 and +3.797 s; F-2n +3.138 s.
   - The join, or the plugin's boot receiver, sets the alarm less than 5 s ahead, and Android pushes it to 5 s (`min_futurity=+5s0ms` on this cloud device).
   - D111 accepts this as the known limit until the application posts the alert itself.
2. **The cost of the 10 s margin is real:** swiped away, opened 8 s before the end, "Accept" 2 s before it: +3.177 s. Under K17 the start would have set it again about 8 s ahead, which is more than 5 s.
   - On this device a margin of about 5.5 s would have avoided it.
   - The right margin depends on Arnaud's phone's `min_futurity`, which I could not read (I connect to no phone).
3. Nothing else: every case expected ON TIME was on time, and nothing was missing or posted twice.

## What I could not do, or did differently
- I cannot hear the sound, and there is no vibrator: the ALARM vibration entries read `ignored_unsupported`.
- **Reviewer item 7 (`min_futurity` on Arnaud's phone): not done.** My brief forbids any phone.
- **The "Accept at once" taps** came 0.58 to 0.76 s after the opening (−1.418 to −1.246 s). The L-20/2 taps came at −1.986 s and −1.997 s. Each row gives the real offsets.
- **Reviewer item 3(b)** asks for "Accept" 1 s after a force-stop opening. My F-2 rows tapped it 0.6 s after the opening. Each gave one post.
- **The F-2 runs:** I cannot tell whether the join's set replaced one set by the receiver only, or also one by the start. At the opening the PendingIntents were new; only the receiver acts before Dart. Inside the margin, the start of K17b should set nothing.
- **Not repeated:** the fault of the package before (OLD-1 of the K17 run), the same version code installed again, and the case of an opening after the end following a force-stop (C+5). None of these was in my list.
- **Screens:** I looked at one picture (the checklist header). The other screens I read from UI dumps.

## The instance
`gmsaas instances stop 554ffd95-c2ef-4dde-9466-7da3322a38d6` at 2026-12-11T05:01:34Z exited 0. Before the stop, no alarm of the package was pending. `gmsaas instances list` after the stop:
```
UUID                                  NAME             ADB SERIAL    STATE
------------------------------------  ---------------  ------------  --------
d2e32707-e1b8-4ed2-9606-9593fe0f6a9c  demo-android-16  0.0.0.0       RECYCLED
```
k17b-verify is no longer listed. demo-android-16 is not ours, and I did not touch it.

## The checkout at the end
- HEAD e231f6714b7a098c5eee4c189c2ae404dbc895ad; `git status --short` is empty.
- The build wrote only into paths that git ignores: `build/` and `android/local.properties` (`flutter.versionCode=1041`).
- I changed and committed nothing.

## Files
Everything is in /tmp/claude-1000/s/999080772659/scratchpad/k17b-verify/ (121 MB, of which 70 MB is the package):
- results.md: the notes, updated after every run;
- runs/: the console output and the alarm, notification, vibrator, audio and logcat dumps of every run;
- the helper scripts, copied from k17-verify, plus cs.sh and two.sh;
- one log per command: 0-doctor.log, 0-list-before.log, 1-build.log, 1-start.log, 1-adbconnect.log, 2-badging.log, 2-permissions.log, 2-apksigner.log, 3-install-old.log, 3-install-new.log, 3-install-older-over.log, 9-stop.log and 9-list-after.log;
- instance.txt: the instance I started.

The k17-verify folder was only read.

## Questions for Arnaud
none
