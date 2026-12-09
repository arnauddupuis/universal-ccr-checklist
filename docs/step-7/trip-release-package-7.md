# Device test of the trip package 7 (commit 23bffec, round K9)

Nothing has to be said first:
- The info is NOT above the critical boxes. In the run, in the record, and at 200%, the two red boxes are drawn above the blue info.
- Android 16 posted the timer notification.
- The permissions are the same as for package 6, and there is no android.permission.INTERNET.

All checks on the device came out right. The instance I started is stopped, and the stop is verified.

## Checkout
- Path: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_cabe54a3-224-1
- `git rev-parse --short HEAD` gives 23bffec (full: 23bffeca991a3b4eaba659480c4ebc90e494980a).
- `git status --short` was empty before and is empty at the end.
- The build output is under build/, which git ignores. I changed no file of the checkout.

## 1. Checklist files generated again before the build (D70 (a))
- `python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen` exited 0. It wrote app-texts.json, cell-types.json and sidewinder.json.
- `cmp` of each file with the file of the same name in assets/checklists/ gave "same" for all three. The folder has the same three files.
- Logs: 1-generate.log and 1-cmp.log.

## 2. The build
- `flutter build apk --release` exited 0. Last lines:
  - `Running Gradle task 'assembleRelease'... 50.3s`
  - `✓ Built build/app/outputs/flutter-apk/app-release.apk (69.5MB)`
- **The package:**
  - Size: 69502979 bytes.
  - sha256: 8a1324e51c8ee5cce250c588bc01b99b6c4aa88d49c400cbc3dc02099c117064
  - Copy: /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-7/universal-ccr-checklist-trip-23bffec.apk
  - sha256 of the copy: 8a1324e51c8ee5cce250c588bc01b99b6c4aa88d49c400cbc3dc02099c117064 (the same, 69502979 bytes).
- **`aapt2 dump badging`** (build-tools 36.0.0), exit 0:
  - `package: name='io.github.arnauddupuis.universalccrchecklist' versionCode='1' versionName='1.0.0'`
  - `minSdkVersion:'34'`, `targetSdkVersion:'36'`
  - `application-label:'CCR Checklist'`
- **`aapt2 dump permissions`**, exit 0. `diff` with the permissions log of package 6 is empty, and `grep -c INTERNET` gives 0. The list:
  ```
  package: io.github.arnauddupuis.universalccrchecklist
  uses-permission: name='android.permission.RECEIVE_BOOT_COMPLETED'
  uses-permission: name='android.permission.SCHEDULE_EXACT_ALARM'
  uses-permission: name='android.permission.VIBRATE'
  uses-permission: name='android.permission.POST_NOTIFICATIONS'
  permission: io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION
  uses-permission: name='io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'
  ```
- **`apksigner verify --print-certs`**, exit 0. I left out the Java native-access warnings. The SHA-256 digest is the same as in docs/step-7/trip-release-package-6.md:
  - `Signer #1 certificate DN: C=US, O=Android, CN=Android Debug`
  - `Signer #1 certificate SHA-256 digest: a95198205ad999f7f152e50013bcd07cbb1efb7cbac7ed6619cf1293dfdbd6c2`

## Device commands
- `gmsaas doctor` exited 0: "Authentication OK. Android SDK OK."
- `gmsaas instances list` before the start listed only demo-android-16, RECYCLED. It is not ours and I did not touch it.
- `gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb trip-dt-package-7 --max-run-duration 90` exited 0. It gave 31bac215-1ddd-482f-988b-3ae3ccc3d3ce, listed as ONLINE.
- `gmsaas instances adbconnect` exited 0 and gave localhost:46391. `adb devices` showed `localhost:46391 device`.
- The device: Android 16, 570x1230 px at 220 dpi (about 414 dp wide).
- I ran `wm dismiss-keyguard` and `svc power stayon true`.
- `adb install -r` of the copy gave "Success". This was a new installation.
- The instance id is in instance.txt of the scratch folder.

## Index of the pictures (index.md, whole)
Folder: /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-7/. The numbers 02 to 04 have no picture: the home screen, "Add a unit" and the new unit were only dumped. Every value typed is INVENTED.

- 01-disclaimer.png: New installation, normal text size (font_scale 1.0), first start: 'Universal CCR Checklist', 'The application does not replace the manufacturer's procedures or proper rebreather training.', 'Do not show anymore', 'Accept'. Right.
- 05-cell1-filled.png: The form 'New cell' of 'Invented Package Seven Unit' (INVENTED name), 'Position 1', 'Galvanic cell' chosen, 'Manufacture date, optional' left EMPTY, 'Installation date, optional' 2026-11-11 (INVENTED). Saved with 'Save the cell'; cells 2 and 3 entered the same way. Right.
- 06-unit-three-cells.png: The unit scrolled to its end after the three cells: 'Cell 2 · Galvanic cell', 'Manufacture date not entered', 'Installed 2026-11-11', blue 'Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.', 'Change the cell'; the same for cell 3 (cell 1 above, scrolled out); 'Correct the unit', 'Archive the unit', 'Delete the unit'. Right.
- 07-run-start.png: 'Start Predive Checklist on Invented Package Seven Unit' touched on the screen of the unit: the dialog 'Metric or Imperial', 'Before the first checklist, choose Metric or Imperial: depths and weights are typed and shown in the units of this setting. It can be changed later in the settings.', 'Metric', 'Imperial'. 'Metric' chosen. Right.
- 08-air-nofocus.png: The run (Metric chosen), step 4 '4. Turn on computer, note millivolts and fill in column 1 and 2 of Linearity Worksheet', 'Not answered', 'Linearity Worksheet', nothing typed, no focus: 'Cell 1' 'MV' empty field 'mV' 'Required' '/ .21:' 'Actual:' '%:'; the same for Cell 2 and Cell 3. Bounds: Cell 1 [33,330][90,363], field 1 [112,363][537,490], Cell 2 [33,616][90,649], field 2 [112,649][537,776], Cell 3 [33,902][90,935]. Right.
- 09-air-focus-cell2.png: Air: 10.3 typed in MV of cell 1 and 10.6 in MV of cell 2 (INVENTED, the fixtures of integration_test/outcomes_test.dart), the focus kept in the field of cell 2 (FOC [112,759][537,847], dark border, cursor after '10.6'): cell 1 '10.3 mV', '/ .21: —', 'Actual:', '%:', blue 'Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.' [55,589][521,688]; Cell 2 [33,726][90,759], '10.6 mV', '/ .21: —' [33,853][537,891], 'Actual:', '%:', the same blue Info [55,985][521,1084]; Cell 3 [33,1122][90,1155]. No warning of a value. Right (the info of cell 1 and of cell 2 are there).
- 10-air-focus-cell1.png: Air: the focus moved from cell 2 to the field of cell 1 (FOC [112,363][537,451], dark border, the text handle under the cursor): every row at the same place as in 09: Cell 1 [33,330][90,363], '/ .21' [33,457][537,495], Info of cell 1 [55,589][521,688], Cell 2 [33,726][90,759], field 2 [112,759][537,847] '10.6', '/ .21' [33,853][537,891], Info of cell 2 [55,985][521,1084], Cell 3 [33,1122][90,1155]. Right (nothing moved).
- 11-oxy-nofocus.png: Oxygen: step 30 '30. Open mouthpiece slightly, flush with oxygen. Monitor cells for smooth, even increases. Calibrate if necessary. Fill column 3 and 4 of Linearity worksheet', 'Linearity Worksheet', before typing: Cell 1 [33,273][90,306] 'Actual' empty field 'mV' [112,306][537,433] 'Required', 'MV: 10.3 mV', '/ .21: —', '%:', then the blue 'Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.' [55,576][521,675]; the same for Cell 2 ('MV: 10.6 mV', Info [55,1016][521,1115]). The navigation bar is black: the field of cell 3 in air (scrolled out) still had the focus. Right.
- 12-oxy-cell1-typing-focus.png: Oxygen: 30.0 typed in 'Actual' of cell 1 (INVENTED), the focus STILL in that field (FOC [112,471][537,559], dark border; the list scrolled so that the field shows): 'MV: 10.3 mV', '/ .21: —', '%: 61.16' (computed by the application), then ONLY the blue 'Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.' [55,708][521,807]. NO warning of the value (no red box). Cell 2 below, its field empty 'Required'. Right.
- 13-oxy-cell1-left.png: Oxygen, D84: the field of cell 2 touched (FOC [112,1032][537,1159]); the line of cell 1, top to bottom: 'Cell 1' [33,438][90,471], field '30.0' [112,471][537,559] (no border now), 'MV: 10.3 mV' [33,565][537,603], '/ .21: —' [33,603][537,642], '%: 61.16' [33,642][537,680], RED 'Critical warning: Below 35 mV.' (text [55,708][521,741]; box drawn y about 692-756), RED 'Critical warning: Below 75 %.' (text [55,785][521,818]; box y about 769-833), BLUE 'Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.' (text [55,862][521,961]; box y about 846-976), then the divider and 'Cell 2' [33,999][90,1032]. The critical boxes are ABOVE the info. Right.
- 14-oxy-cells23-left.png: Oxygen: 48.4 typed in cell 2 and 49.6 in cell 3 (INVENTED fixtures), then the focus left (the menu of the bar opened and closed with the back key; no field FOC, navigation bar back to normal). Line of cell 2, top to bottom: 'Cell 2' [33,265][90,298], field '48.4 mV' [112,298][537,386], 'MV: 10.6 mV' [33,391][537,430], '/ .21: —' [33,430][537,468], '%: 95.88' [33,468][537,507], blue Info [55,534][521,633]; NO critical box. Line of cell 3: 'Cell 3' [33,672][90,705], field '49.6 mV' [112,705][537,793], 'MV: 10.9 mV' [33,798][537,837], '/ .21: —' [33,837][537,875], '%: 95.55' [33,875][537,914], blue Info [55,941][521,1040]; NO critical box. Then the grey 'This version of the application does not show the values of column / .21 yet.' Right.
- 15-oxy-cell1-after-all.png: Oxygen, no field focused, after cells 2 and 3: the line of cell 1 unchanged: 'Cell 1' [33,173][90,206], '30.0 mV', 'MV: 10.3 mV', '/ .21: —', '%: 61.16' [33,376][537,415], RED 'Critical warning: Below 35 mV.' [55,442][521,475], RED 'Critical warning: Below 75 %.' [55,519][521,552], BLUE Info [55,596][521,695]; then Cell 2 '48.4' with only its Info. Right.
- 16-abort-dialog.png: The menu of the bar, 'Abort / Do not dive': the dialog 'Abort this checklist?', 'It is recorded as "Aborted / Do not dive" and can no longer be changed.', 'Reason (optional)' with 'Invented reason package seven' (INVENTED), 'Abort / Do not dive', 'Back to the checklist'. Right.
- 17-past-checklists.png: After 'Abort / Do not dive': the screen of the unit came back with the floating line 'The checklist is aborted and is kept in the past checklists.'; then 'Past checklists' on the screen of the unit: 'Past checklists', the Draft banner, one line '2026-12-09 22:06', 'Predive Checklist', 'Aborted / Do not dive', red 'Critical warning: recorded on this checklist.' with the chevron. Right.
- 18-record-oxy-cell1.png: The record of the aborted run, opened from 'Past checklists': step 30 'Not answered', 'Linearity Worksheet', the line of cell 1 top to bottom: 'Cell 1' [33,479][537,512], 'MV: 10.3 mV' [33,512][537,550], '/ .21: —' [33,550][537,589], 'Actual: 30.0 mV' [33,589][537,627], '%: 61.16' [33,627][537,666], RED 'Critical warning: Below 35 mV.' [55,693][521,726], RED 'Critical warning: Below 75 %.' [55,770][521,803], BLUE 'Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.' [55,847][521,946]; then 'Cell 2' 'MV: 10.6 mV' 'Actual: 48.4 mV' '%: 95.88'. The same order as in the run (critical above the info). Right.
- 19-timed-step-not-allowed.png: Timer: a new run started from the screen of the unit; step 26 '26. Perform negative check on air (should hold .18/.19)', 'Not answered', 'Duration: 60 s, maximum.' (the shortest timed step of docs/content/sidewinder.md: 60 s; the others 'default' and '5 min, minimum'), 'Start timer', the grey box 'The phone will not sound, vibrate or alert at the end of a timer, also when it is locked or the application is in the background: notifications are not allowed.' with 'Allow notifications', '(Longer is not necessary and will damage the diaphragm.)'. Right.
- 20-android-dialog.png: Timer: 'Allow notifications' of the step touched: Android's dialog 'Allow CCR Checklist to send you notifications?', 'ALLOW', 'DON'T ALLOW'. 'ALLOW' touched. Right.
- 21-timer-will-alert.png: Timer: after 'ALLOW' (dumpsys: 'POST_NOTIFICATIONS: granted=true, flags=[ USER_SET|…]'), 'appops set … SCHEDULE_EXACT_ALARM allow' (read back 'SCHEDULE_EXACT_ALARM: allow'), the home key and back through the launcher: step 26 'Duration: 60 s, maximum.', 'Start timer', 'The phone will alert at the end of a timer, also when it is locked or the application is in the background.', '(Longer is not necessary and will damage the diaphragm.)'. Right.
- 22-notif-shade.png: Timer: 'Start timer' touched at 22:20:08 UTC, the home key at once, about 72 s later the shade pulled down ('cmd statusbar expand-notifications'): first 'CCR Checklist • now' with the bell (alerted), 'End of a timer', 'Step 26: 60 s reached.', its icon a box with a tick. dumpsys: 'NotificationRecord(0x010d4e6d: pkg=io.github.arnauddupuis.universalccrchecklist … id=2000100026 … importance=4 … channel=timer-end … flags=AUTO_CANCEL … category=alarm vis=PRIVATE)', 'when=1796854869005' (22:21:09 UTC: 61 s after the start). Right: the timer still alerts.
- (no picture) The timer run cancelled from the menu of the bar: 'Cancel this checklist?', 'It is deleted and is not recorded.', 'Cancel the checklist'; then the home screen with 'The checklist is cancelled and is not recorded.' Right.
- 23-200-record-oxy-cell1.png: 200% (font_scale read back '2.0'): the record of the aborted run (from the unit, 'Past checklists', '2026-12-09 22:06 / Predive Checklist / Aborted / Do not dive / Critical warning: recorded on this checklist.'), step 30, 'Linearity Worksheet', the line of cell 1: 'Cell 1' [33,304][537,362], 'MV: 10.3 mV', '/ .21: —', 'Actual: 30.0 mV', '%: 61.16' [33,552][537,615], RED 'Critical warning: Below 35 mV.' on two lines [55,643][521,758], RED 'Critical warning: Below 75 %.' on two lines [55,802][521,918], then the BLUE 'Info: Its manufacture date is missing: the warning from the manufacture date …' from [55,962] (its end below the bottom edge of the screen: see 24). Nothing cut sideways. Right.
- 24-200-record-oxy-cell1-info.png: 200%: the same record scrolled: '%: 61.16' [33,136][537,200], RED 'Critical warning: Below 35 mV.' [55,227][521,343], RED 'Critical warning: Below 75 %.' [55,387][521,502], BLUE 'Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.' whole on five lines [55,546][521,835], the divider, 'Cell 2' [33,873][537,931] 'MV: 10.6 mV' 'Actual: 48.4 mV'. The critical boxes above the info, nothing cut. Right.

## Point by point
- **Worksheet in air (09, 10): right.**
  - With the focus in cell 2, the blue info of cell 1 [55,589][521,688] and the blue info of cell 2 [55,985][521,1084] are both there. No value is judged.
  - After the focus moved to the field of cell 1, every row has the same bounds as before.
- **Oxygen, while typing (12): right.**
  - Cell 1 shows 30.0 (INVENTED). The application computes and shows "%: 61.16".
  - Only the blue info is drawn. There is no red box.
- **Oxygen, after leaving the field (13): right.** The line of cell 1, top to bottom:
  1. 'Cell 1' [33,438][90,471]
  2. the field '30.0' [112,471][537,559]
  3. 'MV: 10.3 mV' [33,565][537,603]
  4. '/ .21: —' [33,603][537,642]
  5. '%: 61.16' [33,642][537,680]
  6. RED "Critical warning: Below 35 mV." [55,708][521,741]
  7. RED "Critical warning: Below 75 %." [55,785][521,818]
  8. BLUE "Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown." [55,862][521,961]
- **Cells 2 and 3 (14): right.** Cell 2 is 48.4 → '%: 95.88' and cell 3 is 49.6 → '%: 95.55' (fixtures). Each line, top to bottom: the field, MV, / .21, %, then the blue info only. No critical box.
- **Cell 1 after all three cells (15): right.** The order is unchanged.
- **Abort and record (16, 17, 18): right.**
  - The run was aborted with the INVENTED reason "Invented reason package seven".
  - "Past checklists" shows the run as "Aborted / Do not dive" with "Critical warning: recorded on this checklist."
  - In the record, the line of cell 1 in oxygen has the same order: two red boxes, then the info.
- **A timer still alerts (19 to 22): right.**
  - The notification was posted: "End of a timer", "Step 26: 60 s reached.", channel timer-end, importance 4.
  - Its when is 22:21:09 UTC. The start was 22:20:08 UTC, so 61 s.
  - The dumpsys output is in 3-notif-timer.log; the key lines are quoted in the index entry of picture 22.
  - The run was then cancelled.
- **200% (23, 24): right.**
  - font_scale was read back "2.0".
  - The two red boxes are above the info, each on two lines. The info is whole on five lines once scrolled. Nothing is cut sideways.
  - font_scale was set back to 1.0 and read back "1.0".

## WHAT STILL LOOKS WRONG, IN THE ORDER A DIVER WOULD MIND
Nothing I saw on the device. The 61.16% is the application's own computation from the INVENTED readings; I state nothing about what a real cell reads.

## What I could not do, and why
- This device draws no on-screen keyboard. The values were typed with `adb shell input text`.
- A touch on empty space does not take the focus away. To leave the field of cell 3, I opened the menu of the bar and closed it with the back key, as package 6 did.
- One stray touch on the blue info box of cell 1 in air opened nothing.
- The review's extra device checks (R42 cell 3 at 10.5/21.3, R11 at 14 mV, and its point 3, fault G4: focus in another cell's field at R11) were not part of my task and were not run.

## Instance stopped
- `gmsaas instances stop 31bac215-1ddd-482f-988b-3ae3ccc3d3ce` exited 0, with no output.
- `gmsaas instances list` after the stop:
  ```
  UUID                                  NAME             ADB SERIAL    STATE
  ------------------------------------  ---------------  ------------  --------
  d2e32707-e1b8-4ed2-9606-9593fe0f6a9c  demo-android-16  0.0.0.0       RECYCLED
  ```
  trip-dt-package-7 is no longer listed. demo-android-16 is not ours and was not touched.

## Checkout at the end
- `git status --short` of /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_cabe54a3-224-1 is empty.
- HEAD is still 23bffeca991a3b4eaba659480c4ebc90e494980a.

## Scratch folder
/tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-7 (69M). It holds the package copy, gen/, the logs, the pictures, index.md, instance.txt, the helper scripts and dumps/.

## Questions for Arnaud
None.
