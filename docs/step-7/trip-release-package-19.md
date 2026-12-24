<!-- Saved by the main session on 2026-12-23 from the result of the device-tester of the run wf_75f201c8-755, whole. Package: universal-ccr-checklist-trip-177dc6a.apk, sha256 e42cc1b369eb49e99abf388ee09a6b9324047e55d150e43686d64eb76fad973f, versionCode 1163; anything wrong: False. -->

# Device run of the package 177dc6a (versionCode 1163): the three channels, the new lines of the settings, the refusal of a cell in view, the update over e231f67

I made up every value I typed in the application: the unit names "Invented-K19-Unit-A" and "Invented-K19-Unit-Old", the installation date 2025-10-01, the removal date 2025-01-01 and the abort reason. I judged no diving content and no wording. I connected to no phone, changed no code and no tracked file, and did not call the advisor tool. The cloud device has no vibrator and no sound I can hear. What a channel does was read from `dumpsys notification`, `dumpsys alarm` and `dumpsys vibrator_manager`. The device clock is UTC, and the run took place on 2026-12-24, 05:49 to 06:27 UTC.

## Results to read first

**No fault found.**
- **Alerts:** no alert was MISSING, none came TWICE and none was on a WRONG CHANNEL. All five ends of a timer were ON TIME: three on a fresh install, one under e231f67, and one after the update.
- **Refusal to delete a cell:** it was IN VIEW right after the confirm, above the navigation bar, with no scroll. That holds at 100% and at 200%, the first time and again after a scroll that hid it.
- **Settings lines:** every line the settings showed matches a state that `dumpsys` shows. No line was missing in the four states tried.

Points to read, which are not faults:
1. **With "Silent" alone on `timer-end`, `dumpsys` still reads a sound.** It reads `mImportance=2` and still `mSound=content://settings/system/notification_sound`. The application shows "The settings of Android have turned off the sound of these alerts…" together with the importance line. This is how the code is built: `silenceIn` (lib/startup/timer_alerts_wiring.dart, lines 545 to 575) counts an importance below the default as "quiet". The reasons it cites are "LOW makes no sound" (docs/step-5/research/uiux.md, line 1031) and k14-research.md, line 119. The K19 review expected exactly this ("Silent alone: the sound or vibration line plus the lowered line").
2. **The vibration-only channel has no audio attributes and vibrates with usage NOTIFICATION.**
   - The channel reads `mAudioAttributes=null`, `mSound=null`.
   - Its vibration entry in `vibrator_manager` reads `usage: NOTIFICATION`. The entry of "Sound and vibration" reads `usage: ALARM`.
   - This is the same as trip-release-package-18.md, as decision D119 (d) left it. I judge nothing about it.
3. **After the restore, Android keeps a record that the channels were changed.** Each channel is back to importance 4 and to its original sound, but `mUserLockedFields` stays: 4 on `timer-end` and `timer-end-sound-only`, 24 on `timer-end-vibration-only`. It was 0 when they were created. The application then shows no line for any of the three choices.
4. **The new package has exactly the same size in bytes as 4ee1902 (70535167), with a different sha256.** I only note it.

## The checkout

- **Path:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d.
- **HEAD:** `git rev-parse --short HEAD` gave 177dc6a (177dc6ad1b7489ecb0a2caea10da529bc15aad8f), as expected. It was the same at the end.
- **`git status --short`:** empty before the build, after the script and at the end. Every git command ran with `GIT_OPTIONAL_LOCKS=0`.
- **What the build wrote:** only paths git ignores, `build/` and `android/local.properties` (now `flutter.versionCode=1163`).
- **Temporary files:** `TMPDIR` pointed at my scratch folder, which I deleted after the build. Nothing was written under /tmp.

## Point 1: the build by the script

- **Command:** `TMPDIR=<scratch>/tmp/build PATH=/home/arnaud/Local_Installs/flutter/bin:$PATH timeout 1500 tools/build-trip-package.sh /home/arnaud/.claude/jobs/1e84495a/tmp/k19-device/package`. **Exit 0.**
- **Its whole output** (logs/1-build.log):
  ```
  Running Gradle task 'assembleRelease'...
  Font asset "MaterialIcons-Regular.otf" was tree-shaken, reducing it from 1645184 to 3776 bytes (99.8% reduction). Tree-shaking can be disabled by providing the --no-tree-shake-icons flag when building your app.
  Running Gradle task 'assembleRelease'...                           52.3s
  ✓ Built build/app/outputs/flutter-apk/app-release.apk (70.5MB)
  commit: 177dc6ad1b7489ecb0a2caea10da529bc15aad8f
  version code: 1163
  version name: the one of pubspec.yaml (version: 1.0.0+1)
  package: /home/arnaud/.claude/jobs/1e84495a/tmp/k19-device/package/universal-ccr-checklist-trip-177dc6a.apk
  size: 70535167 bytes
  sha256: e42cc1b369eb49e99abf388ee09a6b9324047e55d150e43686d64eb76fad973f
  ```
- **The copy:** /home/arnaud/.claude/jobs/1e84495a/tmp/k19-device-package/universal-ccr-checklist-trip-177dc6a.apk, 70535167 bytes. Its sha256 is `e42cc1b369eb49e99abf388ee09a6b9324047e55d150e43686d64eb76fad973f`, checked again on the copy: the same.
- **`aapt2 dump badging`** (build-tools 36.0.0):
  - versionCode='1163', larger than 1142;
  - versionName='1.0.0';
  - minSdk 34, targetSdk 36, label 'CCR Checklist'.
- **`aapt2 dump permissions`:** RECEIVE_BOOT_COMPLETED, SCHEDULE_EXACT_ALARM, VIBRATE, POST_NOTIFICATIONS, and the permission and uses-permission `io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. This is the same list as trip-release-package-17.md. `grep -c INTERNET` gives 0.
- **`apksigner verify --print-certs`:** exit 0. The signer is C=US, O=Android, CN=Android Debug, with certificate SHA-256 `a95198205ad999f7f152e50013bcd07cbb1efb7cbac7ed6619cf1293dfdbd6c2`. That is the same digest as in package 17.

## The device

- **Before the start:**
  - `gmsaas doctor`: exit 0, "Authentication OK. Android SDK OK.".
  - `gmsaas instances list`: empty. "demo-android-16" was not listed at any time.
- **The instance:** `gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb k19-device --max-run-duration 150` exited 0.
  - UUID 5e8f179b-a2fb-448a-b811-488a56689674; `instances get` showed it ONLINE.
  - `adbconnect` gave localhost:40521.
  - `wm dismiss-keyguard` and `svc power stayon true` both exited 0.
- **The screen:** Android 16, 570x1230 px at 220 dpi.
  - 100% is font_scale 1.0 and 200% is font_scale 2.0. It was set back to 1.0 before the stop.
- **French:** set with `cmd locale set-app-locales <package> --locales fr-FR`, which is the per-application language of Android, not the phone's language. It was then reset to an empty list.
- **Notifications:** allowed with `pm grant … POST_NOTIFICATIONS` (exit 0, granted=true), not with the application's button.
- **Exact alarms:** `appops set io.github.arnauddupuis.universalccrchecklist SCHEDULE_EXACT_ALARM allow`, exit 0.
- **How each end was timed:**
  - The moment of the end is `origWhen` of the package's alarm in `dumpsys alarm`, read right after the Start.
  - The post is the `when` of the record in `dumpsys notification --noredact`.
  - Each time I touched Start, then Home at once, and dumped 72 s later.

## Point 2: a fresh install, one end of a timer on each choice

- **The install:** "Performing Streamed Install / Success", versionCode 1163.
- **The set-up:**
  - disclaimer accepted (f00);
  - unit "Invented-K19-Unit-A" (Sidewinder) with three galvanic cells and no dates;
  - a checklist started in Metric.
- **The timer:** step 26 (60 s), with the application in the background (Home).
- **The shade** was cleared with "Clear all" between the runs.

| Run | Choice in force | Moment of the end | Child 2000100026 posted | Channel | Summary | Sound / vibrate key | Word |
|---|---|---|---|---|---|---|---|
| E1 | Sound and vibration (default) | 05:55:02.000 | 05:55:02.008 (+0.008 s) | `timer-end` | .016, same channel | both on the child | ON TIME |
| E2 | Sound only | 05:59:08.000 | 05:59:08.012 (+0.012 s) | `timer-end-sound-only` | .005 | sound key on the child; vibrate key null | ON TIME |
| E3 | Vibration only | 06:01:58.000 | 06:01:58.004 (+0.004 s) | `timer-end-vibration-only` | .012 | vibrate key on the child; sound key null | ON TIME |

Each end gave one child record and one summary. The package's alarm count went from 2 to 4 to 6 deliveries, two per end. The vibration entries read `usage: ALARM` for E1 and `usage: NOTIFICATION` for E3; both are `ignored_unsupported`, because there is no vibrator.

**The channels after E3** (`dumpsys notification`; runs/e3-vibration-only/channels-raw.txt):

| Channel id | Name | Importance | Sound | Vibration | Usage |
|---|---|---|---|---|---|
| `timer-end` | Timer alerts | 4 | content://settings/system/notification_sound | true | USAGE_ALARM |
| `timer-end-sound-only` | Timer alerts, sound only | 4 | content://settings/system/notification_sound | false | USAGE_ALARM |
| `timer-end-vibration-only` | Timer alerts, vibration only | 4 | null | true | none (`mAudioAttributes=null`) |

This is the same as the table of trip-release-package-18.md. All three had `mUserLockedFields=0` and `mOriginalImp=4`.

## Point 3: the settings screen says what Android changed

| State made on Android's own page of the channel | What `dumpsys` reads then | Lines the settings show | Pictures |
|---|---|---|---|
| Vibration only, untouched | as in the table above | none | s03 |
| Vibration only: "Silent" then "Default" on `timer-end-vibration-only` | importance 3, sound notification_sound, vibration true, audio null, locked 24 | "The settings of Android have given a sound to these alerts, which were chosen as vibration only. It is changed in the notification settings of Android." AND "The settings of Android have lowered the importance of these alerts below the level at which Android shows them over the screen. It is changed in the notification settings of Android." | s07 (100%), s08 (200%), s09 (FR 200%), s10 (FR 100%) |
| Sound only, untouched | importance 4 | none | s11 |
| Sound only: "Silent" then "Default" on `timer-end-sound-only` | importance 3, sound notification_sound, vibration false, USAGE_ALARM, locked 4 | ONLY the importance line | s14 (100%), s15 (200%) |
| Sound and vibration, untouched | importance 4 | none | s16 |
| Sound and vibration: "Silent" alone on `timer-end` | importance 2, sound STILL notification_sound, vibration true, USAGE_ALARM, locked 4 | "The settings of Android have turned off the sound of these alerts…" AND the importance line | s18 |

In French the two lines read "Les réglages d'Android ont donné un son à ces alertes, choisies en vibration seule. Il se change dans les réglages des notifications d'Android." and "Les réglages d'Android ont baissé l'importance de ces alertes sous le niveau auquel Android les affiche par-dessus l'écran. Elle se change dans les réglages des notifications d'Android."

**Set back as far as Android's page allows:**
- `timer-end`: "Default", then "Pop on screen" on (s19).
- `timer-end-sound-only`: "Pop on screen" on (s20).
- `timer-end-vibration-only`: "Pop on screen" on, then Sound "None" in the picker (s21, s22).
- One slip of mine: my first "Pop on screen" tap meant for sound-only landed on the page of `timer-end`, which was still on top. Android had delivered the intent to that page. It turned `timer-end` back to importance 3; one more tap set it to 4 again before I went on.

**What `dumpsys notification` reads at the end** (runs/s3-channels-after-restore.txt):

| Channel id | Importance | Sound | Vibration | Usage | mUserLockedFields |
|---|---|---|---|---|---|
| `timer-end` | 4 | content://settings/system/notification_sound | true | USAGE_ALARM | 4 |
| `timer-end-sound-only` | 4 | content://settings/system/notification_sound | false | USAGE_ALARM | 4 |
| `timer-end-vibration-only` | 4 | null | true | `mAudioAttributes=null` | 24 |

**Lines still shown:** none, for each of the three choices (s23, three pictures). The choice was left on "Sound and vibration".

## Point 4: the refusal to delete a cell is seen

- The run of point 2 was CANCELLED, so it is not recorded.
- Cell 1's installation date was corrected to 2025-10-01, a made-up date 14 months before today (c01). The screen of the cell then says "Warning: Age limit reached: 12 months from its installation." (c02).
- A new checklist was started. Step 3 shows "Cell 1: 14 months, installed on 2025-10-01" with the warning (c03).
- No millivolts were typed. The checklist was aborted with the made-up reason "Invented reason K19 abort before any reading" (c04).
- "Past checklists" shows "2026-12-24 06:14 / Predive Checklist / Aborted / Do not dive / 1 warning recorded" (c05).

On the screen of cell 1, "Delete the cell", then the confirm:

| Text size | Right after the 1st confirm, no scroll | Scrolled: box hidden, button at the bottom | Right after the 2nd confirm |
|---|---|---|---|
| 100% | r03: "Values of recorded checklists point to this cell: it cannot be deleted. Remove it instead." IN VIEW. Its node is [0,1018][570,1164]; the box is drawn down to about y 1151, above the navigation bar. | r04 | r05: IN VIEW again, "Delete the cell" visible above it |
| 200% | r13: IN VIEW, whole (5 lines), node [0,829][570,1164] | r14 | r15: IN VIEW again, button visible |

The cell was kept each time. r01/r11 show the screen before the delete, and r02/r12 the dialog "Delete this cell? The cell and its dates are deleted. This cannot be undone.".

**Another refused action:** "Remove the cell" with the made-up removal date 2025-01-01, which is before the installation date. The screen shows "This date is before 2025-10-01." under the date field, in view, and the cell is not removed (r21, 100%). This is a check of the field, not the outcome box of a write. A refused change, a refused save of a new cell and a refused "Put the cell back" were not produced.

## Point 5: the package he has, then the new one over it

1. **The old package installed:**
   - `adb uninstall`: Success.
   - The sha256 of build/trip/universal-ccr-checklist-trip-e231f67.apk is `3a9510fe75af70b172af22f2e8663d2f7df28cfd12b06896d7ffab290d36541f`, as expected.
   - `adb install`: "Performing Streamed Install / Success", versionCode 1041.
2. **The set-up under it:**
   - disclaimer accepted (u00);
   - unit "Invented-K19-Unit-Old" (Sidewinder) with three galvanic cells;
   - `pm grant` and `appops` both exited 0;
   - a checklist started in Metric.
3. **One end under the old package** (U1, step 26, application in the background):
   - The moment was 06:23:01.000. The child was posted at 06:23:01.014 on `timer-end` and the summary at .006: **ON TIME**, once.
   - Channel `timer-end`: importance 4, notification_sound, vibration true, USAGE_ALARM (runs/u1-old-package-default/channel-timer-end.txt).
4. **The new package over it:** `adb install -r` of 177dc6a answered "Performing Streamed Install / **Success**", versionCode 1163.
   - POST_NOTIFICATIONS was still granted and SCHEDULE_EXACT_ALARM still allow.
   - When opened: the disclaimer (u03). After Accept: the run, kept, 0/34, started 06:21 (u04).
   - Home: "Checklist in progress: Predive Checklist, Invented-K19-Unit-Old, 2026-12-24", with the unit and its cells (u05). **Kept.**
   - Settings: "Sound and vibration" checked, no line (u06).
5. **The channel `timer-end` before and after the update:** the line of the preference list is IDENTICAL, character for character, `mLastNotificationUpdateTimeMs` included (runs/u-before-update-channels.txt, runs/u-after-update-channels.txt).
6. **One end under the new package with the default choice** (U2):
   - The moment was 06:26:36.000. The child was posted at 06:26:36.006 on `timer-end` and the summary at .012: **ON TIME, once**.
   - After that post, the `timer-end` line differs only in `mLastNotificationUpdateTimeMs` (1798093381218 → 1798093596213). No other channel was created.
7. **The older package over the new one:** Android REFUSED it. Plain `adb install` exited 1, and `install -r` gave the same answer:
   ```
   Performing Streamed Install
   adb: failed to install /home/arnaud/Code/universal-ccr-checklist/build/trip/universal-ccr-checklist-trip-e231f67.apk: Failure [INSTALL_FAILED_VERSION_DOWNGRADE: Downgrade detected: Update version code 1041 is older than current 1163]
   ```
   The version code was still 1163 afterwards. No alarm of the package was pending before the stop.

## The pictures

**Folder:** /home/arnaud/.claude/jobs/1e84495a/tmp/k19-device/pictures/, with 61 pictures and index.md. I looked at every picture, at full size or side by side.

| File | Screen | State | Language | Text size | Anything that looks wrong |
|---|---|---|---|---|---|
| f00-fresh-disclaimer-en-100 | disclaimer | fresh install | EN | 100% | nothing |
| s01-settings-sound-only-chosen-en-100 | Settings, End of a timer | Sound only chosen | EN | 100% | nothing |
| s02-settings-vibration-only-chosen-en-100 | same | Vibration only chosen | EN | 100% | nothing |
| s03-vibonly-baseline-noline-en-100 | Settings | vib-only, channel untouched | EN | 100% | no line (as expected) |
| s04-android-channel-vibonly-before-en-100 | Android's page "Timer alerts, vibration only" | as created | EN | 100% | Android screen; no Vibration switch (no vibrator) |
| s05-android-channel-vibonly-silent-en-100 | same | "Silent" | EN | 100% | Android screen |
| s06-android-channel-vibonly-default-en-100 | same | then "Default": Pop on screen off, Sound "Default notification sound" | EN | 100% | Android screen |
| s07-vibonly-soundgiven-lowered-en-100-01, -02 | Settings | vib-only: importance 3 plus a sound | EN | 100% | both lines in one grey box; nothing cut |
| s08-vibonly-soundgiven-lowered-en-200-01 … -05 | Settings | same | EN | 200% | nothing cut, no overlap |
| s09-vibonly-soundgiven-lowered-fr-200-01 … -04 | Réglages | same | FR | 200% | nothing cut |
| s10-vibonly-soundgiven-lowered-fr-100-01, -02 | Réglages | same | FR | 100% | -01 ends with the box at the screen edge (scroll position); -02 shows it whole |
| s11-soundonly-baseline-noline-en-100 | Settings | sound-only, untouched | EN | 100% | no line |
| s12 / s13-android-channel-soundonly-silent / -default-en-100 | Android's page "sound only" | Silent / Default | EN | 100% | Android screens |
| s14-soundonly-lowered-en-100 | Settings | sound-only, importance 3 | EN | 100% | importance line only; nothing cut |
| s15-soundonly-lowered-en-200-01 … -04 | Settings | same | EN | 200% | nothing cut |
| s16-sav-baseline-noline-en-100 | Settings | Sound and vibration, untouched | EN | 100% | no line |
| s17-android-channel-timerend-silent-en-100 | Android's page "Timer alerts" | Silent | EN | 100% | Android screen |
| s18-sav-silent-sound-lowered-en-100 | Settings | timer-end importance 2 | EN | 100% | sound line plus importance line; nothing cut |
| s19 / s20 / s22-android-channel-…-restored-en-100 | Android's pages | importance 4 again | EN | 100% | Android screens |
| s21-android-sound-picker-none-en-100 | Android's sound picker, vibration only | None | EN | 100% | Android screen |
| s23-restored-noline-sound-and-vibration / -sound-only / -vibration-only-en-100 | Settings | after the restore | EN | 100% | no line for any choice |
| c01-cell1-correct-date-en-100 | Correct the cell | 2025-10-01 typed | EN | 100% | the keyboard's bar covers the lower half of "Save the cell" (keyboard shown) |
| c02-cell1-screen-old-date-en-100 | screen of cell 1 | age warning | EN | 100% | nothing |
| c03-run-step3-age-en-100 | run, step 3 | 14 months plus the warning | EN | 100% | nothing |
| c04-abort-dialog-en-100 | Abort this checklist? | reason typed | EN | 100% | nothing |
| c05-history-list-en-100 | Past checklists | Aborted, 1 warning recorded | EN | 100% | nothing |
| r01 / r11-cell1-before-delete-en-100 / -en-200 | screen of cell 1 | before the delete | EN | 100% / 200% | nothing |
| r02 / r12-delete-confirm-dialog | Delete this cell? | | EN | 100% / 200% | the dialog promises a deletion that is then refused (as package 17, f12) |
| r03 / r13-refusal-after-confirm-1 | screen of cell 1 | right after the 1st confirm | EN | 100% / 200% | refusal IN VIEW, whole, above the navigation bar |
| r04 / r14-scrolled-refusal-hidden | same | box hidden, button at the bottom | EN | 100% / 200% | nothing |
| r05 / r15-refusal-after-confirm-2 | same | right after the 2nd confirm | EN | 100% / 200% | refusal IN VIEW again, button visible |
| r21-remove-date-refused-en-100 | Remove the cell | 2025-01-01 | EN | 100% | "This date is before 2025-10-01." under the field |
| u00-old-disclaimer-en-100 | disclaimer | e231f67 | EN | 100% | nothing |
| u01 / u02-old-run-… | run, step 26 | e231f67, before and after its end | EN | 100% | nothing |
| u03-new-disclaimer-after-update-en-100 | disclaimer | new package after install -r | EN | 100% | nothing |
| u04-new-after-accept-en-100 | run | the run kept | EN | 100% | nothing |
| u05-new-home-after-update-en-100 | home | checklist in progress, unit kept | EN | 100% | nothing |
| u06-new-settings-default-choice-en-100 | Settings | Sound and vibration, no line | EN | 100% | nothing |

## NOT SOURCED, and what only his phone can show

- **What a channel does in practice:**
  - The vibration felt, for "Sound and vibration" and "Vibration only": every vibration entry here is `ignored_unsupported`.
  - The sound heard.
  - What usage NOTIFICATION changes for the vibration of "Vibration only" (silent mode, Do Not Disturb, its strength).
- **The vibration lines of the settings** ("vibration turned off" and "both off"): this device's channel page has no Vibration switch.
- **His phone's own channel page:**
  - whether "Silent" then "Default" gives the same importance 3 and the same sound there;
  - whether "Pop on screen" brings the importance back to 4.
- **Whether TalkBack announces the same refusal a second time.** TalkBack was not used.
- **The read of the kept choice:** whether it ever fails on a device, and what then happens to an adopted alert (D119, the third point of K19). It cannot be forced without root.

## What could not be done, or was done differently

- **Refusals of the other screens of a cell:**
  - A refused change, new-cell save and "Put the cell back" were not produced.
  - A refusal, then a failure, then the refusal again: not produced, because I know of no way to make a write fail on the device.
  - Only the removal with a date before the installation was tried. It gives a check under the field, not the outcome box of a write.
- **Points 3 and 4 of the K19b review** (the content moving down when typing after a refusal; a data change under the box) were not in my task and were not run.
- **Notifications** were allowed with `pm grant`, not with the application's button.
- **French** was set as the language of the application through Android's per-application language, not as the phone's language. Android's own channel pages stayed in English.
- **A slip of mine** while setting the channels back, written in point 3. It was corrected before the final reading.
- **The runs:** the run of point 2 was cancelled. The run of point 4 is recorded as aborted. The run of point 5 was left in progress on the device when it was stopped.

## The instance

`gmsaas instances stop 5e8f179b-a2fb-448a-b811-488a56689674`: exit 0, at about 06:27:30Z. `gmsaas instances list` after the stop:
```
UUID    NAME    ADB SERIAL    STATE
------  ------  ------------  -------
```
k19-device is no longer listed. "demo-android-16" was never listed during this run, and I did not touch it.

## Files

- **Scratch folder:** /home/arnaud/.claude/jobs/1e84495a/tmp/k19-device/ (77 MB):
  - results.md, updated after every step;
  - logs/: 0-doctor, 0-list-before, 1-build, 1-badging, 1-permissions, 1-apksigner, 2-start, 2-adbconnect, 3-install-fresh, 5-uninstall, 5-old-sha, 5-install-old, 5-install-new-over-old, 5-install-older-over-new, 5-install-r-older-over-new, 6-stop, 6-list-after;
  - runs/: for each end of a timer, the alarm dumps before and after, the notification dump and a summary, plus the channel files of points 3 and 5;
  - bin/ (my helper scripts), dumps/ (UI dumps and side-by-side copies), package/, pictures/, instance.txt.
- **Package copy:** /home/arnaud/.claude/jobs/1e84495a/tmp/k19-device-package/universal-ccr-checklist-trip-177dc6a.apk, sha256 e42cc1b369eb49e99abf388ee09a6b9324047e55d150e43686d64eb76fad973f.

## Questions for Arnaud

none
