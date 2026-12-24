<!-- Saved by the main session on 2026-12-23 from the result of the first device-tester of the run wf_07d813ea-66f, whole. Package: universal-ccr-checklist-trip-4ee1902.apk, sha256 fd99f1a3377403834c423e693cc7901a851d782ce5f873f0d6f84fa3a30fc7e0, versionCode 1142. -->

# Device run of the package 4ee1902 (versionCode 1142): the rounds of 2026-12-23, screen by screen

Every value I typed in the application is INVENTED: the unit names, the location, the millivolts, the installation date 2025-10-01, the abort reason and the level numbers. I judged no diving content and no wording. I connected to no phone, changed no code and no tracked file, and did not call the advisor tool. The cloud device has no vibrator and no sound I can hear. What a channel does was read from `dumpsys notification` and `dumpsys alarm`.

## Results to read first

1. **Vibration off, and both sound and vibration off, could NOT be set.** The cloud device has no vibrator, so Android's page of the channel shows no vibration switch (a09). Only these were done:
   - sound off: the line "The settings of Android have turned off the sound of these alerts…" appears (a11, a22 at 200%, a31/a34 in French);
   - importance "Silent" with no sound: the same sound line (a14);
   - restored: the line goes (a15, a37).
   - The vibration line and the "both" line were never seen. They need a device with a vibrator, such as his Pixel 8a.
2. **The values the delay refuses (25, 0, a decimal, letters) cannot be typed.** The delay is a drop-down list: "Default (6 h)", 1 h to 24 h, and "Off: the offer never appears" (a02, a35). Nothing else can be chosen, so there was no refusal message to photograph. Nothing set, 1 h, 24 h and Off were photographed (a01-05, a05, a03, a04).
3. **A run started under the OLD package keeps "—" in the "/ .21" column after the update** (03-new-after-accept.png; its description reads "column / .21: not shown"). A run started under the new package shows 2 decimals, cut: 49.04 / 50.47 / 51.90 mV for 10.3 / 10.6 / 10.9 mV (e01, e04). He has a run in progress on his phone only if he left one open.
4. **Deleting a cell that a recorded checklist points to:**
   - The application first shows the usual "Delete this cell? The cell and its dates are deleted. This cannot be undone." (f12).
   - After "Delete the cell", nothing visible changes. The refusal "Values of recorded checklists point to this cell: it cannot be deleted. Remove it instead." is drawn below the button, outside the screen (f13; its box starts at y 1142, the navigation bar at 1164). It is seen only after a scroll (f14). The cell is kept.
5. **The settings line about silenced alerts is not shown for a choice whose channel does not exist yet.** With "Sound only" or "Vibration only" chosen before any alert on their channel, no line appears (a12, a32, a33). The ARB description says this is how it is built ("it does not exist before its first alert").
6. **In French:**
   - The typed fields keep a decimal point ("10.3", "47.2") while the computed lines under them use a comma ("49,04 mV", "Actual : 47,2 mV"), in the same row (e11, e12).
   - The cell type names stay in English in titles and headings ("Cellule 2 · Solid state sensor", "Galvanic cell / Cellule galvanique", d21).
   - Android's page of the channel keeps the English name "Timer alerts", given when the channel was created under English (a36).
7. **The record of the abort** (f07):
   - Cell 1: "Warning: Age limit reached." The run screen said "Warning: Age limit reached: 12 months from its installation." (f03).
   - Cells 2 and 3 show nothing but "no installation date, so its age cannot be counted."
   - The history list says "1 warning recorded".
8. **Developer notes are still shown to the diver** (not of these rounds): "Not decided yet (question cell-types.Q2)." on the screen of a cell (b07, b22), and "Not decided yet: this level cannot be changed." in the levels (d01).
9. **Not done:** the pictures in French at 200%. French was done at 100% for (a) to (e).

## The checkout

- Path: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d.
- HEAD 4ee190287b897e9a84d0a8672614851a0589df22 (`git rev-parse --short HEAD` = 4ee1902, as expected).
- `git status --short` was empty before the build, after the script and at the end.
- The build wrote only into paths git ignores: build/, and android/local.properties (flutter.versionCode=1142).
- The script's temporary folder was pointed at my scratch folder (`TMPDIR`) so that nothing was written under /tmp. I deleted that folder afterwards.

## Point 1: the build by the script

- **Command:** `TMPDIR=<scratch>/tmpdir PATH=/home/arnaud/Local_Installs/flutter/bin:$PATH timeout 1500 tools/build-trip-package.sh /home/arnaud/.claude/jobs/1e84495a/tmp/answers-device-a/package`. **Exit 0.**
- **Its whole output** (logs/1-build.log):
  ```
  Running Gradle task 'assembleRelease'...
  Font asset "MaterialIcons-Regular.otf" was tree-shaken, reducing it from 1645184 to 3776 bytes (99.8% reduction). Tree-shaking can be disabled by providing the --no-tree-shake-icons flag when building your app.
  Running Gradle task 'assembleRelease'...                           54.2s
  ✓ Built build/app/outputs/flutter-apk/app-release.apk (70.5MB)
  commit: 4ee190287b897e9a84d0a8672614851a0589df22
  version code: 1142
  version name: the one of pubspec.yaml (version: 1.0.0+1)
  package: /home/arnaud/.claude/jobs/1e84495a/tmp/answers-device-a/package/universal-ccr-checklist-trip-4ee1902.apk
  size: 70535167 bytes
  sha256: fd99f1a3377403834c423e693cc7901a851d782ce5f873f0d6f84fa3a30fc7e0
  ```
- **The package:**
  - Copy: /home/arnaud/.claude/jobs/1e84495a/tmp/answers-device-package/universal-ccr-checklist-trip-4ee1902.apk.
  - 70535167 bytes, sha256 `fd99f1a3377403834c423e693cc7901a851d782ce5f873f0d6f84fa3a30fc7e0`. Checked again on the copy: the same.
- **`aapt2 dump badging`** (build-tools 36.0.0): versionCode='1142' (greater than 1041), versionName='1.0.0', targetSdkVersion 36, label 'CCR Checklist'.
- **`aapt2 dump permissions`:** RECEIVE_BOOT_COMPLETED, SCHEDULE_EXACT_ALARM, VIBRATE, POST_NOTIFICATIONS, and the permission and uses-permission `…DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. This is the same list as in trip-release-package-16.md. `grep -c INTERNET` gives 0.
- **`apksigner verify --print-certs`:** exit 0. CN=Android Debug, SHA-256 `a95198205ad999f7f152e50013bcd07cbb1efb7cbac7ed6619cf1293dfdbd6c2`, the same digest as before.

## The device

- **Before the start:** `gmsaas doctor` exit 0 ("Authentication OK. Android SDK OK."). `gmsaas instances list` was empty.
- **Instance:** 94310274-d491-4125-8ea0-05eb00851c20, named answers-device-a, recipe dba512d7-021a-4f18-8fe5-38d4548dbcfb, `--max-run-duration 180`.
  - `instances start` exit 0, and `instances get` showed it ONLINE.
  - `adbconnect` gave localhost:39681.
  - `wm dismiss-keyguard` and `svc power stayon true` both exited 0.
- **Android:** 16, 570x1230 px at 220 dpi, about 414 dp wide. Clock 2026-12-24 00:52 GMT at the start.
- **Text size:** font_scale 1.0 for 100% and 2.0 for 200% (the largest step of Android's slider). It was put back to 1.0 at the end.
- **French:** set in Android's own Settings > Languages (Français (France) moved first, "CHANGE"), then English again the same way. persist.sys.locale read fr-FR, then en-US.

## Point 2: each install and Android's answer

1. **The package he has:**
   - `build/trip/universal-ccr-checklist-trip-e231f67.apk`, sha256 3a9510fe75af70b172af22f2e8663d2f7df28cfd12b06896d7ffab290d36541f, as expected.
   - `adb install`: "Performing Streamed Install / Success", versionCode 1041.
2. **The set-up under it** (invented values):
   - disclaimer accepted;
   - unit "Invented-Answers-Unit-A" (Sidewinder), three galvanic cells, no dates;
   - a checklist started in Metric, location "Invented-Answers-Reef", steps 1 to 3 ticked;
   - millivolts in air 10.3 / 10.6 / 10.9. The old package showed "/ .21: —" with "This version of the application does not show the values of column / .21 yet."
3. **The permissions:**
   - Notifications were allowed with `pm grant … POST_NOTIFICATIONS` (exit 0, granted=true), not with the application's button.
   - `appops set io.github.arnauddupuis.universalccrchecklist SCHEDULE_EXACT_ALARM allow`: exit 0.
   - I left with Home and came back.
4. **The new package over it:** `adb install -r`: "Performing Streamed Install / Success".
   - versionCode 1142; the notifications still granted; exact alarms still allow.
   - When opened: the disclaimer. After Accept: the run at step 4, "3 / 34", with 10.3 / 10.6 / 10.9 and the location kept.
   - Home: "Checklist in progress: Predive Checklist, Invented-Answers-Unit-A, 2026-12-24", with the unit and its cells. **Kept.** "/ .21" still showed "—" in that run (point 3 above).
5. **The older package over the new one:** exit 1. Android REFUSED it:
   ```
   Performing Streamed Install
   adb: failed to install /home/arnaud/Code/universal-ccr-checklist/build/trip/universal-ccr-checklist-trip-e231f67.apk: Failure [INSTALL_FAILED_VERSION_DOWNGRADE: Downgrade detected: Update version code 1041 is older than current 1142]
   ```
   The version code was still 1142 afterwards.

## Point 3: the pictures

**Folder:** /home/arnaud/.claude/jobs/1e84495a/tmp/answers-device-a/pictures/ (212 files). The index is pictures/index.md, copied below. I looked at every series, at full size or side by side.

**The channels, from Android's records:**
- There is no channel before the first alert.
- After the end of step 26 (60 s, application in the background), `dumpsys notification` showed channel `timer-end` "Timer alerts": importance 4, sound notification_sound, vibration enabled, usage USAGE_ALARM.
- Two records were posted on `timer-end`: 2000100026 and the summary 2147483647, in group ccr-group:timer-end.
- The channels `timer-end-sound-only` and `timer-end-vibration-only` were never created: no alert ended under those choices.
- Before the stop, `dumpsys alarm` showed no pending alarm of the package. The step 34 timer I had started and stopped left none.

### Installs
- 00-old-disclaimer.png | disclaimer | old package e231f67, first start | EN | 100% | nothing
- 01-old-run-before-update.png | run screen | old package, 3/34, before the update | EN | 100% | nothing
- 02-new-disclaimer-after-update.png | disclaimer | new package, first opening after `install -r` | EN | 100% | nothing
- 03-new-after-accept.png | run screen, step 4 worksheet | new package, run kept | EN | 100% | "/ .21" still shows "—" in this run started under the old package
- 04-new-home-after-update.png | home | "Checklist in progress", the unit and its cells | EN | 100% | nothing

### (a) Settings
- a01-settings-en-100-01 … -05 | settings, whole | default, delay "Default (6 h)" | EN | 100% | the delay is a drop-down list, not a typed field
- a02-delay-menu-en-100-01, -02 | delay drop-down | Default (6 h), 1 h … 24 h, "Off: the offer never appears" | EN | 100% | no other value can be chosen
- a03-delay-24h / a04-delay-off / a05-delay-1h (en-100) | settings, end | 24 h / Off / 1 h | EN | 100% | nothing
- a06 / a07 / a08 (timer choices, en-100) | End of a timer | Sound only / Vibration only / Sound and vibration | EN | 100% | nothing
- a09-android-channel-timer-end-01, -02 | Android's page of the channel | importance 4, sound on | EN | 100% | no vibration switch on this device (no vibrator)
- a10-android-sound-picker | Android's sound picker | | EN | 100% | Android screen
- a11-silenced-sound-en-100 | End of a timer | channel sound None (mSound=null) | EN | 100% | grey line "The settings of Android have turned off the sound of these alerts. It is changed in the notification settings of Android."; nothing cut
- a12-silenced-other-choice-sound-only-en-100 | same | the same Android state, "Sound only" chosen | EN | 100% | no line (its channel does not exist yet)
- a13-android-channel-silent | Android's page of the channel | importance Silent (2), sound None | EN | 100% | Android screen
- a14-silenced-silent-and-no-sound-en-100 | End of a timer | Silent + no sound | EN | 100% | the same sound line
- a15-silenced-restored-line-gone-en-100 | same | channel restored | EN | 100% | the line is gone
- a20-settings-en-200-01 … -07 | settings, whole | | EN | 200% | nothing cut; radio buttons and icons stay small
- a21-delay-menu-en-200 | delay drop-down | | EN | 200% | nothing
- a22-silenced-sound-en-200 | End of a timer | sound None | EN | 200% | the line on 6 lines, readable
- a31-settings-fr-100-01 … -05 | "Réglages", whole | sound None | FR | 100% | the line "Les réglages d'Android ont coupé le son de ces alertes…"; nothing cut
- a32 / a33 (fr-100) | Fin d'un minuteur | Son seul / Vibration seule | FR | 100% | no line (channel not created)
- a34-timer-sound-and-vibration-silenced-fr-100 | same | Son et vibration, sound None | FR | 100% | the line comes back
- a35-delay-menu-fr-100-01, -02 | Délai | "Par défaut (6 h)" … "Désactivée : la proposition n'apparaît jamais" | FR | 100% | nothing
- a36-android-channel-fr | Android's page of the channel | phone in French | FR | 100% | name and description stay in English
- a37-silenced-restored-line-gone-fr-100 | Fin d'un minuteur | sound set again | FR | 100% | the line is gone

### (b) The cells
- b01-form-galvanic-new-en-100-01 | "New cell", unit B, position 1 | Galvanic | EN | 100% | no warning
- b02-form-galvanic-new-en-200-01, -02 | same | | EN | 200% | no warning; the hint "YYYY-MM or YYYY-MM-DD" wraps "DD" to a second line
- b03-form-solid-new-en-100-01, -02 | "New cell", position 2 | Solid state, BEFORE saving | EN | 100% | orange "Warning: A solid state sensor on this model: the only CCR model on our list that officially supports solid state sensors is the Halcyon Symbios."; nothing cut
- b04-form-solid-new-en-200-01, -02 | same | | EN | 200% | warning on 7 lines, readable; the hint wraps
- b05-unitB-solid-en-100-01 … -03 | screen of unit B | after saving | EN | 100% | the warning under cell 2; nothing cut
- b06-unitB-solid-en-200-01 … -05 | same | | EN | 200% | nothing cut
- b07-cell2-solid-screen-en-100-01, -02 | screen of cell 2 | saved | EN | 100% | the warning is shown; the developer note "Not decided yet (question cell-types.Q2)."
- b08-cell2-solid-screen-en-200-01 … -04 | same | | EN | 200% | nothing cut
- b09-form-solid-saved-correct-en-100-01, -02 / b10 (en-200, 3) | "Correct the cell" | solid state, after saving | EN | 100/200% | the warning is shown again
- b11-form-correct-galvanic-en-100-01, -02 / b12 (en-200, 2) | "Correct the cell" | Galvanic chosen, not saved | EN | 100/200% | no warning
- b21-unitB-solid-fr-100-01 … -03 | "Recycleur" | solid saved | FR | 100% | "Avertissement : Un capteur à état solide…"; the type names stay in English in the row titles
- b22-cell2-solid-screen-fr-100-01, -02 | "Cellule" | | FR | 100% | "Cellule 2 · Solid state sensor" / "Capteur à état solide"; the Q2 note
- b23 (fr-100, 2) / b24 (fr-100, 2) | "Corriger la cellule" | solid / galvanic | FR | 100% | English type name with the French name under it; warning / no warning
- b25 (fr-100, 2) / b26 (fr-100, 1) | "Nouvelle cellule", position 3 | solid before saving / galvanic | FR | 100% | warning / no warning

### (c) A unit with none of its cells entered
- c01-unitB-nocell-en-100-01, -02 | screen of unit B | no cell | EN | 100% | red "Critical warning: None of the cells of this unit is entered."; nothing cut
- c02-unitB-nocell-en-200-01 … -03 | same | | EN | 200% | nothing cut
- c03-home-nocell-en-200-01 … -05 / c04-home-nocell-en-100-01 … -03 | home | unit B's card with the critical warning | EN | 200/100% | nothing cut
- c05-unitB-onecell-en-100-01, -02 / c06 (en-200, 4) | screen of unit B | ONE galvanic cell | EN | 100/200% | no critical warning; "Cell 2: not entered", "Cell 3: not entered"
- c07-home-onecell-en-200-01, -02 / c08-home-onecell-en-100-01 | home | one cell | EN | 200/100% | c07-01 starts with the card's name half under the bar (scroll position)
- c21-unitC-nocell-fr-100-01, -02 / c22-home-nocell-fr-100-1, -2 | unit C (created in French) / home | no cell | FR | 100% | "Avertissement critique : Aucune cellule de ce recycleur n'est saisie."
- c23-unitC-onecell-fr-100-01, -02 / c24-home-onecell-fr-100-1, -2 | same | one cell | FR | 100% | no critical warning

### (d) The editor of the levels
- d01-levels-en-100-01 … -03 | "Cell levels", whole | as shipped: millivolts in air Info below 10, Warning below 9.5, Critical below 9 mV | EN | 100% | "Not decided yet: this level cannot be changed." (solid state, not of this round)
- d02-level-dialog-en-100 | the dialog of the Warning level | 9.5 | EN | 100% | nothing
- d03-level-refused-en-100 / d04-level-refused-en-200 | same | 8.5 typed (below the critical 9), Save | EN | 100/200% | REFUSED: the dialog stays open with "With this number, the levels of this reading would be out of order."
- d05-level-equal-typed-en-100 / d06-level-equal-accepted-en-100 | | 9 typed (EQUAL to the critical level) | EN | 100% | ACCEPTED: "Warning: below 9 mV", "Changed by you", "Shipped value: 9.5 mV"
- d07-levels-equal-en-200-01 … -05 | whole | equal value | EN | 200% | nothing cut
- d08-level-set-back-en-100 | | "Back to the shipped value" | EN | 100% | back to 9.5, no confirmation asked
- d21-levels-fr-100-01 … -03, d22 … d25 | the same in French | refused "Avec ce nombre, les niveaux de cette mesure ne seraient plus dans l'ordre."; 9 accepted "Changé par vous"; set back | FR | 100% | the type headings stay in English

### (e) The worksheet (a run started under the new package)
- e01-ws-air-en-100-1 … -4 | step 4 + worksheet | air 10.3/10.6/10.9 | EN | 100% | "/ .21: 49.04 / 50.47 / 51.90 mV"; step 4 reads "…fill in column 1 of Linearity Worksheet"
- e02-ws-air-en-200-0-step4-text, e02-…-1 … -7 | same | | EN | 200% | nothing cut
- e03-ws-oxygen-empty-en-100-1 … -4 | step 30 + worksheet | oxygen empty | EN | 100% | step 30 reads "…Calibrate if necessary. Fill column 3 of Linearity worksheet"
- e04-ws-oxygen-typed-en-100-1 … -4 | same | oxygen 47.2/48.4/49.6 | EN | 100% | "%: 96.23 / 95.88 / 95.55", with no % sign after the number
- e05-ws-oxygen-typed-en-200-1 … -9 | same | | EN | 200% | the first picture starts at "mouthpiece" (the line "30. Open" is just above it, seen in e04)
- extra/e05x-ws-step4-after-oxygen-en-200-1 … -8 | step 4's worksheet after the oxygen readings | | EN | 200% | it now shows "Actual: 49.6 mV", "%: 95.55"
- e11-ws-air-fr-100-1 … -4 / e12-ws-oxygen-typed-fr-100-1 … -4 | the same in French | | FR | 100% | "49,04 mV"; a point in the typed field, a comma in the computed lines

### (f) An abort before any reading
- f01-cell1-correct-date-en-100 | "Correct the cell", cell 1 of unit A | 2025-10-01 typed | EN | 100% | nothing
- f02-cell1-screen-old-date-en-100-01, -02 | screen of cell 1 | "Warning: Age limit reached: 12 months from its installation." | EN | 100% | nothing
- f03-run-step3-age-en-100-1, -2 | the new run, step 3 | "Cell 1: 14 months, installed on 2025-10-01" plus the orange warning; cells 2 and 3 "no installation date, so its age cannot be counted." plus infos | EN | 100% | nothing cut
- f04-abort-dialog-en-100 | "Abort this checklist?" | reason "Invented reason: abort before any reading"; no millivolts typed | EN | 100% | nothing
- f05-after-abort-en-100 | screen of the unit | | EN | 100% | no message confirms the abort
- f06-history-list-en-100 | "Past checklists" | "2026-12-24 01:59 / Aborted / Do not dive / 1 warning recorded" | EN | 100% | nothing
- f07-record-aborted-en-100-01 … -15 | the record, whole | | EN | 100% | cell 1 "Warning: Age limit reached."; nothing for cells 2 and 3; the note "These installation dates and ages are computed from the cells as they are recorded today: they are not stored with this checklist."
- f08-delete-cell2-dialog-en-100 / f09-after-delete-cell2-en-100 | cell 2 | deleted: ALLOWED | EN | 100% | nothing
- f10-unitA-after-delete-cell2-en-100-01, -02 | screen of the unit | | EN | 100% | "A checklist is recorded on this unit: it can be archived, not deleted."
- f11-cell1-screen-after-abort-en-100-01, -02 / f12-delete-cell1-answer-en-100 | cell 1 | "Delete the cell" touched: the normal confirmation dialog | EN | 100% | the dialog promises a deletion that is then refused
- f13-delete-cell1-after-confirm-en-100 | cell 1 | after confirming | EN | 100% | the refusal is drawn outside the visible screen
- f14-delete-cell1-refusal-scrolled-en-100 | same, scrolled | "Values of recorded checklists point to this cell: it cannot be deleted. Remove it instead." | EN | 100% | nothing cut
- extra/x-unitA-run-in-progress-fr-100-01 … -03 | screen of unit A (taken by mistake) | | FR | 100% | nothing

**What (f) shows, in short:**
- Step 3 showed the age warning for cell 1 only.
- The record carries "Warning: Age limit reached." for cell 1 and nothing for cells 2 and 3.
- Deleting cell 2 was allowed.
- Deleting cell 1 was refused, as written above.

## What could not be done, or was done differently

- **Vibration off and both off in Android's settings:** not possible here (no vibrator, no switch).
- **The refused delays:** the delay is a drop-down list, so nothing can be typed.
- **French at 200%:** not done.
- **Notifications** were allowed with `pm grant`, not with the application's button.
- **Units B and C:** (b) was done on unit B (Sidewinder), not on unit A. This kept unit A's three galvanic cells for (f). Unit C was created in French so that (c) could be photographed again with no cell. (f) was done in English at 100%; the task did not mark it for 200% or French.
- **Two runs were cancelled:** the one started under the old package, then the run of (e). Only the run of (f) is recorded.
- **The channel `timer-end` after my changes:** its sound is now content://settings/system/alarm_alert, where it was notification_sound when created. The instance is gone.
- **No on-screen keyboard is drawn** on this cloud device (it has a physical keyboard).
- **The cases of K18 and the ten settings cases of the review** (D118 (g)) were not in my task and were not run.

## The instance

`gmsaas instances stop 94310274-d491-4125-8ea0-05eb00851c20`: exit 0. `gmsaas instances list` after the stop:
```
UUID    NAME    ADB SERIAL    STATE
------  ------  ------------  -------
```
answers-device-a is no longer listed. No other instance was listed at any time.

## Files

- Scratch: /home/arnaud/.claude/jobs/1e84495a/tmp/answers-device-a/ (101 MB):
  - results.md, updated after every step;
  - logs/: 0-doctor, 0-list-before, 1-build, 2-badging, 2-permissions, 2-apksigner, 3-start, 3-adbconnect, 4-install-old, 4-install-new, 4-install-older-over, the 5-notif-* dumps, 9-alarm-before-stop, 9-stop, 9-list-after;
  - bin/ (my helper scripts), dumps/ (UI dumps and side-by-side copies), package/, pictures/, instance.txt.
- Package copy: /home/arnaud/.claude/jobs/1e84495a/tmp/answers-device-package/universal-ccr-checklist-trip-4ee1902.apk, sha256 fd99f1a3377403834c423e693cc7901a851d782ce5f873f0d6f84fa3a30fc7e0.

## Questions for Arnaud

none
