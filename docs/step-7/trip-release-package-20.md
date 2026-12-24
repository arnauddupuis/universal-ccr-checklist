<!-- Saved by the main session on 2026-12-24 from the result of the device-tester of the run wf_a4bc8b70-b32, whole. Package: universal-ccr-checklist-trip-0a799b3.apk, sha256 0e6c1315114b678cc7be87152f7918923a5580c6ad6eebab9d68eea12b49f670, versionCode 1239; anything wrong: False. -->

# Device run of the package 0a799b3 (versionCode 1239): the four-sentence disclaimer, its notice, the About row, the abort with a timer running

I made up every value I typed in the application:
- the unit names "Invented-TX-Unit-A", "Invented-TX-Unit-Old" and "Invented-TX-Unit-B";
- the locations "Invented-TX-Reef", "Invented-TX-Old-Reef" and "Invented-TX-Reef-B";
- the abort reason "Invented-reason-TX-abort-with-timer-running".

I did not type any millivolts or dates. I judged no diving content and no wording. I connected to no phone, changed no code and no tracked file, and did not call the advisor tool. The cloud device has no vibrator and no sound I can hear. The device clock is UTC. The run took place on 2026-12-24, from about 12:04 to 12:37 UTC.

## Results to read first

**I found no fault.**
- **The disclaimer after an update:** it was SHOWN, with its four sentences, after `install -r` over 177dc6a and again over e231f67. In both cases the old disclaimer had been accepted with "Do not show anymore" ticked.
- **The disclaimer after it was accepted again:**
  - After an accept with the box unticked, it was shown again at the next start, as it should be.
  - After an accept with the box ticked, it was NOT shown again, in both update paths.
- **Every sentence, the checkbox and "Accept" can be reached** in every language and size I tried.
- **The notice that the translation was not checked:** present in Spanish, German and Polish, above the four sentences. Absent in English and French.
- **The abort:** no alarm of the package was left after it. Both pending alarms were cancelled at the moment of the confirm, and no notification was posted at the planned end.
- **The end of a timer:** ON TIME, posted once (child +0.005 s, summary +0.013 s).

Points to read, which are not faults:
1. **At 200%, French and Spanish need a scroll to reach "Accepter" / "Aceptar"** (d10-01, d20-01). The screen scrolls and both buttons are then whole (d10-02, d20-02). English at 200% fits with no scroll (u111, d01). German and Polish were only tried at 100%, as asked; they fit with no scroll.
2. **The record of a checklist aborted while the timer ran** shows on step 26:
   - "Not answered", "Duration: 60 s, maximum.", "Held 0:33 of 60 s.";
   - a red "Critical warning: The test was stopped before its duration." (b07-10);
   - in the list of past checklists: "Critical warning: recorded on this checklist." (b06).
   I report it and judge nothing.
3. **`dumpsys notification` does not print the description of a channel.** It shows `mDescription=hasDescription `, also with `--noredact`, and the device has no root. I read the description on Android's own page of the channel instead (e02-01): "The alerts at the end of the timer of a checklist step."
4. **The About screen shows "1.0.0" (the version name), not the version code.** Under the licence line it also shows the four sentences of the disclaimer.
5. **After the abort, a message was briefly on screen.** The UI dump taken just after the confirm held "The checklist is aborted and is kept in the past checklists.", but the picture taken a moment later (b05) no longer shows it.
6. **A slip of mine in point 3.** On the first attempt my tap hit the title of the Metric/Imperial dialog, so no checklist was started under e231f67 before the update. I declared that attempt VOID (pictures/void/) and redid point 3 from the uninstall. The results below are from the second attempt.

## The checkout

- **Path:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d.
- **HEAD:** `git rev-parse --short HEAD` gave 0a799b3 (0a799b355d8788a0d5c4fc3cc984370bc9f6af4d), as expected, before and at the end.
- **`git status --short`:** empty before the build, after the script and at the end. Every git command ran with `GIT_OPTIONAL_LOCKS=0`.
- **What the build wrote:** only paths git ignores (`build/`, `android/local.properties`).
- **Temporary files:** `TMPDIR` pointed at `<scratch>/tmp/build`, which I deleted afterwards. I wrote nothing under /tmp myself. The Bash tool of the harness keeps the output of one command that ran in the background under /tmp/claude-1000/.

## Point 1: the build by the script

- **Command:** `TMPDIR=<scratch>/tmp/build PATH=/home/arnaud/Local_Installs/flutter/bin:$PATH timeout 1500 tools/build-trip-package.sh /home/arnaud/.claude/jobs/1e84495a/tmp/texts-device/package`. **Exit 0.**
- **Its whole output** (logs/1-build.log):
  ```
  Running Gradle task 'assembleRelease'...
  Font asset "MaterialIcons-Regular.otf" was tree-shaken, reducing it from 1645184 to 3776 bytes (99.8% reduction). Tree-shaking can be disabled by providing the --no-tree-shake-icons flag when building your app.
  Running Gradle task 'assembleRelease'...                           57.0s
  ✓ Built build/app/outputs/flutter-apk/app-release.apk (70.6MB)
  commit: 0a799b355d8788a0d5c4fc3cc984370bc9f6af4d
  version code: 1239
  version name: the one of pubspec.yaml (version: 1.0.0+1)
  package: /home/arnaud/.claude/jobs/1e84495a/tmp/texts-device/package/universal-ccr-checklist-trip-0a799b3.apk
  size: 70617087 bytes
  sha256: 0e6c1315114b678cc7be87152f7918923a5580c6ad6eebab9d68eea12b49f670
  ```
- **The copy:** /home/arnaud/.claude/jobs/1e84495a/tmp/texts-device-package/universal-ccr-checklist-trip-0a799b3.apk, 70617087 bytes. Its sha256 is `0e6c1315114b678cc7be87152f7918923a5580c6ad6eebab9d68eea12b49f670`, checked again on the copy: the same.
- **`aapt2 dump badging`** (build-tools 36.0.0):
  - versionCode='1239', larger than 1163;
  - versionName='1.0.0';
  - minSdk 34, targetSdk 36, label 'CCR Checklist'.
- **`aapt2 dump permissions`:** RECEIVE_BOOT_COMPLETED, SCHEDULE_EXACT_ALARM, VIBRATE, POST_NOTIFICATIONS, and the permission and uses-permission `io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. This is the same list as trip-release-package-19.md. `grep -c INTERNET` gives 0.
- **`apksigner verify --print-certs`:** exit 0. The signer is C=US, O=Android, CN=Android Debug, with certificate SHA-256 `a95198205ad999f7f152e50013bcd07cbb1efb7cbac7ed6619cf1293dfdbd6c2`. That is the same digest as in package 19.

## The device

- **Before the start:**
  - `gmsaas doctor`: exit 0, "Authentication OK. Android SDK OK.".
  - `gmsaas instances list`: empty. "demo-android-16" was never listed during this run.
- **The instance:** `gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb texts-device --max-run-duration 150` exited 0.
  - UUID 20a9a0da-4852-40eb-bc9c-ed9b2311385b; `instances get` showed it ONLINE.
  - `adbconnect` gave localhost:39613, listed as `device`.
  - `wm dismiss-keyguard` and `svc power stayon true` both exited 0.
- **The screen:** Android 16, 570x1230 px at 220 dpi (about 414 dp wide).
  - 100% is font_scale 1.0 and 200% is font_scale 2.0. It was set back to 1.0 before the stop.
- **The language:** the PHONE's language, set in Android's own Settings > Languages: add the language, drag it to first place, confirm the dialog "Change system language…".
  - `persist.sys.locale` read fr-FR, es-ES, de-DE, pl-PL, fr-FR, then en-US at the end.
  - `cmd locale` on this device only sets the language of one application, so I did not use it.
- **Notifications:** allowed with `pm grant … POST_NOTIFICATIONS` (exit 0), not with the application's button.
- **Exact alarms:** `appops set … SCHEDULE_EXACT_ALARM allow`, exit 0.

## Point 2: the update over 177dc6a

1. **The old package installed:**
   - The sha256 of build/trip/universal-ccr-checklist-trip-177dc6a.apk is `e42cc1b369eb49e99abf388ee09a6b9324047e55d150e43686d64eb76fad973f`, as expected.
   - `adb install`: "Performing Streamed Install / Success", versionCode 1163.
2. **The set-up under it:**
   - its disclaimer has ONE sentence (u100); "Do not show anymore" ticked (u101), then Accept;
   - unit "Invented-TX-Unit-A" (Sidewinder) with three galvanic cells and no dates;
   - a checklist started in Metric, location "Invented-TX-Reef" (u102).
3. **Closed and opened again** (`am force-stop`, then launch): the disclaimer was **NOT shown**. It went straight to the run screen (u103).
4. **The new package over it:** `adb install -r` answered "Performing Streamed Install / **Success**", versionCode 1239.
   - When opened: **THE DISCLAIMER WAS SHOWN, WITH FOUR SENTENCES** (UI dump, whole): "The application does not replace the manufacturer's procedures or proper rebreather training. Your life is in danger if a checklist is not completed correctly. The application warns of an out-of-range or failed item and records it; a critical warning does not prevent finishing a checklist. Whether you dive your unit or not is your responsibility."
   - At 100% (u110) and at 200% (u111), every sentence, the checkbox and Accept were in view. **No scroll was needed at either size.**
5. **Accepted WITHOUT ticking:**
   - the run was kept: 0/34, location "Invented-TX-Reef" (u112);
   - Home shows "Checklist in progress: Predive Checklist, Invented-TX-Unit-A, 2026-12-24" with the unit and its three cells (u113). **Kept.**
6. **Closed and opened:** the disclaimer was **SHOWN again** (u114), as it should be with the box unticked.
7. **Ticked and accepted** (u115). Closed and opened: **NOT shown** (u116).
8. **The older package over the new one:** Android REFUSED it. Plain `install` and `install -r` both exited 1:
   ```
   Performing Streamed Install
   adb: failed to install /home/arnaud/Code/universal-ccr-checklist/build/trip/universal-ccr-checklist-trip-177dc6a.apk: Failure [INSTALL_FAILED_VERSION_DOWNGRADE: Downgrade detected: Update version code 1163 is older than current 1239]
   ```
   The version code was still 1239 afterwards.

## Point 3: the update over e231f67

This is the second attempt; the first was void, as written above.

1. **The old package installed:**
   - `adb uninstall io.github.arnauddupuis.universalccrchecklist`: Success.
   - The sha256 of build/trip/universal-ccr-checklist-trip-e231f67.apk is `3a9510fe75af70b172af22f2e8663d2f7df28cfd12b06896d7ffab290d36541f`, as expected.
   - `adb install`: Success, versionCode 1041.
2. **The set-up under it:**
   - its disclaimer has one sentence (u200); ticked, then Accept;
   - unit "Invented-TX-Unit-Old" (Sidewinder) with three galvanic cells;
   - a checklist started in Metric, location "Invented-TX-Old-Reef" (u201).
3. **The new package over it:** `adb install -r` answered "Performing Streamed Install / **Success**", versionCode 1239.
   - When opened: the disclaimer was **SHOWN, with its four sentences** (u210).
   - Ticked and accepted: the run was kept (u211). Home shows "Checklist in progress: Predive Checklist, Invented-TX-Unit-Old, 2026-12-24" with the unit (u212).
   - Closed and opened: **NOT shown** (u213).

## Point 4: the disclaimer in the other languages

Before each language I ran `adb shell pm clear io.github.arnauddupuis.universalccrchecklist` (Success), so that the disclaimer is shown. The phone's language was changed as described under "The device".

| Language | Size | Notice | What is in view | Pictures |
|---|---|---|---|---|
| FR | 200% | **none** | four sentences and the checkbox in view; "Accepter" is half under the navigation bar: **a scroll is needed**, then it is whole | d10-01, d10-02 |
| FR | 100% | none | all in view, no scroll | d11 |
| ES | 200% | **"Esta traducción no ha sido revisada por un buceador humano."**, in a blue info box ABOVE the four sentences | **a scroll is needed**; then "No volver a mostrar" and "Aceptar" are whole | d20-01, d20-02 |
| ES | 100% | the same notice, above | all in view | d21 |
| DE | 100% | **"Diese Übersetzung wurde nicht von einem menschlichen Taucher geprüft."**, above | four sentences, the checkbox and "Akzeptieren" in view, no scroll | d30 |
| PL | 100% | **"To tłumaczenie nie zostało sprawdzone przez żywego nurka."**, above | four sentences, the checkbox and "Akceptuj" in view, no scroll | d40 |
| EN | 200% | none | all in view, no scroll | d01 |

The phone was set back to English (en-US) at the end, and stayed English for points 5 (EN part) to 7.

## Point 5: the About row

- **The last row of the settings:** "À propos" in French (a10 at 100%, a11 at 200%) and "About" in English (a00).
- **The About screen in French at 200%** (a20-01, a20-02; it scrolls). From top to bottom it shows:
  - "Universal CCR Checklist";
  - "Version de l'application 1.0.0";
  - "Copyright 2026 Arnaud Dupuis";
  - "Sous licence Apache License, Version 2.0";
  - then the four sentences of the disclaimer in French.
- **In French at 100%** (a21): the same.
- **In English** (a01 at 100%, a02-01/-02 at 200%): "Universal CCR Checklist", "Application version 1.0.0", "Copyright 2026 Arnaud Dupuis", "Licensed under the Apache License, Version 2.0", and the four English sentences.
- **The way back:** the arrow at the top left ("Retour" / "Back") and Android's Back both return to the settings, at their last row.

## Point 6: an abort with a timer running (English)

1. **A fresh install for points 6 and 7:** `adb uninstall` Success, then `adb install` of the new package, "Performing Streamed Install / Success". `pm grant` and `appops` both exited 0.
   - `dumpsys notification` showed no channel of the package before the first alert.
   - The set-up: unit "Invented-TX-Unit-B" (three galvanic cells), a checklist started in Metric, location "Invented-TX-Reef-B".
2. **The timer:** step 26, the first timed step ("Perform negative check on air…", 60 s), started at about 12:27:06 (b00, b01 "0:54 left").
   - `dumpsys alarm` then showed two RTC_WAKEUP alarms of the package, `origWhen=2026-12-24 12:28:06.000`, tag `ScheduledNotificationReceiver` (runs/b-alarm-timer-running.txt).
3. **The abort while it ran:**
   - The menu of the run screen showed "Abort / Do not dive" and "Cancel the checklist" (b02).
   - I chose "Abort / Do not dive". The dialog "Abort this checklist?" opened (b03); I typed the invented reason (b04) and confirmed at about 12:27:39.
   - **What follows:** the application went to the unit screen (b05). The UI dump of that moment held "The checklist is aborted and is kept in the past checklists.", which the picture taken a moment later no longer shows.
4. **`dumpsys alarm` after the abort:** **NO alarm of the package is pending** (0 `Alarm{…io.github.arnauddupuis.universalccrchecklist}` entries). Its history of recent alarms shows both alarms cancelled at the confirm:
   ```
   u0a123:
     #1: Reason=alarm_cancelled elapsed=-5s807ms rtc=2026-12-24 12:27:39.678
         type=RTC_WAKEUP tag=*walarm*:io.github.arnauddupuis.universalccrchecklist/com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver
     #2: Reason=alarm_cancelled elapsed=-5s809ms rtc=2026-12-24 12:27:39.676
         type=RTC_WAKEUP tag=*walarm*:io.github.arnauddupuis.universalccrchecklist/com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver
   ```
5. **After the planned end** (dumped at 12:29:35): no notification record of the package, still no pending alarm, and no channel created.
6. **The history:**
   - The list "Past checklists" shows "2026-12-24 12:26 / Predive Checklist / Aborted / Do not dive / Critical warning: recorded on this checklist." (b06).
   - The record, whole, is in 15 pictures (b07-01 to b07-15). It shows "Aborted / Do not dive" and "Reason given for the abort: Invented-reason-TX-abort-with-timer-running".
   - **Step 26** (b07-10): "Not answered", "Duration: 60 s, maximum.", "**Held 0:33 of 60 s.**" and a red "**Critical warning: The test was stopped before its duration.**". 0:33 matches the 33 s between the start (12:27:06) and the abort (12:27:39).
   - The other timed steps (31, 34) read "The timer was not run.". I judge nothing.
7. **The failing write cannot be forced on a device.** I know of no way to make the database write of the abort fail here without root. The text TX686 and the path of a failed abort were NOT seen.

## Point 7: one end of a timer with the default choice, the application in the background

- **The default choice** on this fresh install was "Sound and vibration"; it was checked in the settings (a00) before the reinstall.
- **The end:**
  - A new checklist; step 26 (60 s) started, then Home at once (device clock 12:34:38.5).
  - `dumpsys alarm`: two alarms with `origWhen=2026-12-24 12:35:39.000`. **The moment of the end is 12:35:39.000.**
  - `dumpsys notification --noredact`, dumped at 12:35:52 (runs/e1-notif.txt):
    - child id 2000100026: `when=1798115739005`, i.e. **12:35:39.005 (+0.005 s)**, `channel=timer-end`, category alarm;
    - summary id 2147483647: `when=1798115739013`, 12:35:39.013 (+0.013 s), `channel=timer-end`, GROUP_SUMMARY.
  - One record each; 0 alarms of the package pending afterwards.
  - **Channel id: `timer-end`. Word: ON TIME.**
- **The channels the new package created on this fresh install:** ONLY `timer-end`.
  - Its line in `dumpsys notification` reads: `NotificationChannel{mId='timer-end', mName=Timer alerts, mDescription=hasDescription , mImportance=4, …}`.
  - Also: sound content://settings/system/notification_sound, vibration enabled, usage USAGE_ALARM, mUserLockedFields=0.
  - The description is redacted by dumpsys, even with `--noredact`, and there is no root to read the policy file. **Android's own page of the channel** (Settings > notifications of the application > "Timer alerts", e02-01) **shows the description: "The alerts at the end of the timer of a checklist step."**

## The pictures

**Folder:** /home/arnaud/.claude/jobs/1e84495a/tmp/texts-device/pictures/, with 60 pictures, 2 void ones in void/, and index.md. I looked at every picture, at full size or side by side.

Several pictures have a 1 px light-green frame along the screen edges. Android or the cloud device draws it, not the application.

| File | Screen | State | Language | Text size | Anything that looks wrong |
|---|---|---|---|---|---|
| u100-177dc6a-disclaimer-en-100 | disclaimer | 177dc6a, first start | EN | 100% | nothing; ONE sentence |
| u101-177dc6a-disclaimer-ticked-en-100 | disclaimer | box ticked | EN | 100% | nothing |
| u102-177dc6a-run-start-en-100 | run screen | run started | EN | 100% | nothing |
| u103-177dc6a-reopen-no-disclaimer-en-100 | run screen | reopened: no disclaimer | EN | 100% | nothing |
| u110-new-disclaimer-after-update-en-100 | disclaimer | new package after install -r over 177dc6a | EN | 100% | nothing; four sentences, no scroll |
| u111-new-disclaimer-after-update-en-200-01 | disclaimer | same | EN | 200% | nothing; fits without a scroll; the checkbox stays small |
| u112-new-after-accept-run-kept-en-100 | run screen | after the unticked Accept | EN | 100% | nothing |
| u113-new-unit-kept-en-100 | home | in progress, unit kept | EN | 100% | nothing |
| u114-new-reopen-unticked-en-100 | disclaimer | shown again after the unticked accept | EN | 100% | nothing |
| u115-new-ticked-en-100 | disclaimer | ticked | EN | 100% | nothing |
| u116-new-reopen-after-ticked-not-shown-en-100 | run screen | not shown | EN | 100% | nothing |
| u200-e231f67-disclaimer-en-100 | disclaimer | e231f67 | EN | 100% | nothing; one sentence |
| u201-e231f67-run-en-100 | run screen | e231f67 run | EN | 100% | nothing |
| u210-new-disclaimer-after-update-from-e231f67-en-100 | disclaimer | new package over e231f67 | EN | 100% | nothing; four sentences |
| u211 / u212 / u213-…-from-e231f67-en-100 | run / home / run | kept; reopened, not shown | EN | 100% | nothing |
| void/u201-attempt1…, void/u210-attempt1… | unit screen / disclaimer | void first attempt of point 3 | EN | 100% | my slip |
| d01-disclaimer-en-200 | disclaimer | after pm clear | EN | 200% | nothing; no notice |
| d10-disclaimer-fr-200-01, -02 | disclaimer | top / scrolled | FR | 200% | -01: "Accepter" half under the navigation bar (a scroll is needed); -02: whole |
| d11-disclaimer-fr-100 | disclaimer | | FR | 100% | nothing; no notice |
| d20-disclaimer-es-200-01, -02 | disclaimer | top / scrolled | ES | 200% | notice above; a scroll is needed; -02: checkbox and "Aceptar" whole |
| d21-disclaimer-es-100 | disclaimer | | ES | 100% | nothing |
| d30-disclaimer-de-100 | disclaimer | | DE | 100% | nothing |
| d40-disclaimer-pl-100 | disclaimer | | PL | 100% | nothing |
| a10 / a11-settings-end-fr-100 / -200 | Réglages, end | "À propos" last | FR | 100% / 200% | nothing (a11 starts mid-line: scroll position) |
| a20-about-fr-200-01, -02 | À propos | top / end | FR | 200% | nothing cut across the two |
| a21-about-fr-100 | À propos | | FR | 100% | nothing |
| a00-settings-end-en-100 | Settings, end | "About" last | EN | 100% | nothing ("Notifications are not allowed" after pm clear) |
| a01-about-en-100, a02-about-en-200-01, -02 | About | | EN | 100% / 200% | nothing cut |
| f00-fresh-disclaimer-en-100 | disclaimer | fresh install | EN | 100% | nothing |
| b00 / b01-step26-…-en-100 | run, step 26 | before / timer running | EN | 100% | nothing |
| b02-run-menu-en-100 | run menu | | EN | 100% | nothing |
| b03 / b04-abort-dialog-…-en-100 | "Abort this checklist?" | empty / reason typed | EN | 100% | nothing |
| b05-after-abort-en-100 | unit screen | after the confirm | EN | 100% | the message seen in the UI dump is no longer on the picture |
| b06-history-list-en-100 | Past checklists | aborted record | EN | 100% | nothing |
| b07-record-aborted-en-100-01 … -15 | the record, whole | | EN | 100% | nothing cut; -10: step 26 "Held 0:33 of 60 s." plus the critical warning |
| e02-android-channel-timer-end-01, -02 | Android's channel page "Timer alerts" | after the end | EN | 100% | Android screen; the description is shown |

## What could not be done, or was done differently

- **The failing write of the abort** cannot be forced on a device, so TX686 was not seen.
- **The channel description** is not in `dumpsys` (redacted, no root). It was read on Android's channel page.
- **German and Polish** were done at 100% only, as asked.
- **The abort and the end of a timer** were done in English at 100% only, as asked.
- **Point 3 was done twice:** the first attempt was void because of my mis-tap.
- **Points 6 and 7 used a fresh install** (uninstall, then install of the new package), so that point 7 reads the channels of a fresh install.
- **Notifications** were allowed with `pm grant`, not with the application's button. `pm clear` removes that grant (a00 shows "Notifications are not allowed").
- **What only his phone can show:** the sound heard and the vibration felt, since the cloud device has no vibrator and no audible sound.
- **The runs:** the run of point 6 is recorded as aborted. The run of point 7 was left in progress on the device when it was stopped.

## The instance

`gmsaas instances stop 20a9a0da-4852-40eb-bc9c-ed9b2311385b`: exit 0, at about 12:37 UTC. `gmsaas instances list` after the stop:
```
UUID    NAME    ADB SERIAL    STATE
------  ------  ------------  -------
```
texts-device is no longer listed. "demo-android-16" was never listed during this run, and I did not touch it.

## Files

- **Scratch folder:** /home/arnaud/.claude/jobs/1e84495a/tmp/texts-device/ (79 MB):
  - results.md, updated after every step;
  - logs/: 0-doctor, 0-list-before, 1-build, 1-status-after, 1-badging, 1-permissions, 1-apksigner, 2-start, 2-adbconnect, 2-old-shas, 2-install-177dc6a, 2-install-new-over-177dc6a, 2-install-177dc6a-over-new, 2-install-r-177dc6a-over-new, 3-*, 3b-*, 6-uninstall, 6-install-fresh, 8-stop, 8-list-after;
  - runs/: the alarm and notification dumps of points 6 and 7;
  - bin/ (my helper scripts), dumps/ (UI dumps and contact sheets), package/, pictures/, instance.txt.
- **Package copy:** /home/arnaud/.claude/jobs/1e84495a/tmp/texts-device-package/universal-ccr-checklist-trip-0a799b3.apk, sha256 0e6c1315114b678cc7be87152f7918923a5580c6ad6eebab9d68eea12b49f670.

## Questions for Arnaud

none
