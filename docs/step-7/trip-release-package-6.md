# Device test of the K8 package (317c59d): report

Nothing needs to be said first. Android 16 posted the timer notification. After one refusal, the line "Notifications are still not allowed; they are turned on in the notification settings of Android." is there. The permissions are the same as in trip-release-package-5.md, with no android.permission.INTERNET.

## The checkout
- Path: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_48d015a2-ad0-1
- `GIT_OPTIONAL_LOCKS=0 git rev-parse --short HEAD`: 317c59d (full hash 317c59d718cb0a277bfbe77f0e5e8503b6e4dc9b).
- `git status --short`: empty before the work and empty at the end.
- What the work left in the checkout: `build/`, which git ignores (`!! build/`). I changed no tracked file.

## Point 1: the checklist files compared before the build (D70 (a))
- `python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen`: exit 0. It wrote app-texts.json, cell-types.json and sidewinder.json.
- `cmp` of each file with assets/checklists/: no file differs ("same app-texts.json", "same cell-types.json", "same sidewinder.json"). The build went ahead.

## Point 2: the build and the package
- `flutter build apk --release`: **EXIT 0**. Last lines:
  - `Running Gradle task 'assembleRelease'... 45.2s`
  - `✓ Built build/app/outputs/flutter-apk/app-release.apk (69.5MB)`
- The package:
  - size 69502979 bytes
  - sha256 `b29965cd81dd944f95063b32932addbebdbcc8a233c1258a437b0364f19cdc1f`
- `aapt2 dump badging` (build-tools 36.0.0), exit 0:
  - `package: name='io.github.arnauddupuis.universalccrchecklist' versionCode='1' versionName='1.0.0'`
  - `minSdkVersion:'34'`, `targetSdkVersion:'36'`
  - `application-label:'CCR Checklist'`
  - `application: label='CCR Checklist' icon='res/BW.xml'`
- `aapt2 dump permissions`, exit 0. `diff` with the log of package 5 is empty, and `grep -c INTERNET` gives 0. The list:
  ```
  uses-permission: name='android.permission.RECEIVE_BOOT_COMPLETED'
  uses-permission: name='android.permission.SCHEDULE_EXACT_ALARM'
  uses-permission: name='android.permission.VIBRATE'
  uses-permission: name='android.permission.POST_NOTIFICATIONS'
  permission: io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION
  uses-permission: name='io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'
  ```
- `apksigner verify --print-certs`: exit 0 (I left out the Java native-access warnings). The digest is the same as in trip-release-package-5.md:
  - `Signer #1 certificate DN: C=US, O=Android, CN=Android Debug`
  - `Signer #1 certificate SHA-256 digest: a95198205ad999f7f152e50013bcd07cbb1efb7cbac7ed6619cf1293dfdbd6c2`
- The copy: /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-6/universal-ccr-checklist-trip-317c59d.apk
  - size 69502979 bytes
  - sha256 `b29965cd81dd944f95063b32932addbebdbcc8a233c1258a437b0364f19cdc1f`

## The device
- `gmsaas doctor`: exit 0 ("Authentication OK.", "Android SDK OK.").
- `gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb trip-dt-package-6 --max-run-duration 120`: exit 0. Instance 733328b0-5eef-46df-9864-f4499cf2f8f4, listed ONLINE.
- `adbconnect`: localhost:42367.
- The screen: 570x1230 px at 220 dpi, Android 16.
- I ran `wm dismiss-keyguard` and `svc power stayon true`.
- `adb install`: Success. On the new installation, POST_NOTIFICATIONS is `granted=false, flags=[ USER_SENSITIVE_WHEN_GRANTED|USER_SENSITIVE_WHEN_DENIED]`.
- Everything I typed is INVENTED:
  - unit "Invented Package Six Unit";
  - three galvanic cells with no manufacture date, installed 2026-11-11;
  - the reading 10.3 mV, which is the fixture `sidewinder.C1` position 1 of integration_test/outcomes_test.dart;
  - abort reason "Invented reason package six";
  - location "Invented reef six".
- The run was started from the screen of the unit, with Metric chosen.

## The index of the pictures (whole)
Folder: /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-6/ (the same text is in index.md there).

- 01-disclaimer.png: First start after a new installation, normal text size: 'Universal CCR Checklist', 'The application does not replace the manufacturer's procedures or proper rebreather training.', 'Do not show anymore', 'Accept'. Right.
- 02-home.png: Home after 'Accept': 'CCR Checklist', Settings gear, 'Your units', 'No unit yet.', 'Add a unit', 'Checklists of the application', 'Sidewinder', Draft banner, 'Predive Checklist'. No dialog of Android. Right.
- 03-unit-three-cells.png: The unit 'Invented Package Six Unit' (INVENTED) scrolled to its end after the three cells were entered (each galvanic, no manufacture date, installed 2026-11-11, INVENTED): 'Cell 2 · Galvanic cell', 'Manufacture date not entered', 'Installed 2026-11-11', the Info 'Its manufacture date is missing: the warning from the manufacture date cannot be shown.', 'Change the cell'; the same for cell 3; 'Correct the unit', 'Archive the unit', 'Delete the unit'. Right.
- 04-a-air-nofocus.png: (a) Step 4 '4. Turn on computer, note millivolts and fill in column 1 and 2 of Linearity Worksheet', 'Not answered', 'Linearity Worksheet', no field focused, nothing typed: 'Cell 1' 'MV' empty field 'mV', 'Required', '/ .21:', 'Actual:', '%:'; the same for Cell 2; Cell 3 begins. NO Info box of the manufacture date under any cell of the worksheet while nothing is typed (the blue box at the top is the end of step 3's Info of cell 3). Bounds: Cell 1 label [33,506][90,539], field [112,539][537,665], '/ .21' [33,671][537,704], Cell 2 label [33,792][90,825], field [112,825][537,951]. Right (the Info of the cell is drawn in the worksheet only once a reading of that cell is typed: see 06).
- 05-a-air-focus-cell1.png: (a) The field of cell 1 touched (dump: EditText [112,539][537,665] FOC; its border darker; the navigation bar turned black with the down arrow: an input method is up but draws nothing on this device). Every bound identical to 04: Cell 1 [33,506][90,539], '/ .21' [33,671][537,704], Cell 2 [33,792][90,825], field 2 [112,825][537,951]. Still no Info in the worksheet (none was there before the focus). Right (nothing moved).
- 06-a-air-typed-cell1.png: (a) 10.3 typed in MV of cell 1 (INVENTED: the fixture sidewinder.C1 position 1 of integration_test/outcomes_test.dart), focus kept (FOC): '10.3 mV', '/ .21: —', 'Actual:', '%:', then the blue box 'Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.' [55,764][521,863] appears WHILE TYPING (as the first report warned); 'Required' is gone; Cell 2 moved from [33,792] to [33,902][90,935] (the 'Required' line out, the Info in). No judgement of the value is shown. Right (the info is about the cell; the move is the Info appearing with the first reading, not a jump at the focus).
- 07-a-air-focus-cell2.png: (a) The field of cell 2 touched (FOC on [112,935][537,1061]); cell 1 keeps '10.3 mV', '/ .21: —' and its Info [55,764][521,863] (same bounds as 06); Cell 2 at [33,902][90,935] (same as 06). Nothing moved. This is also the BEFORE picture of the menu test. Right.
- 08-a-air-menu-open.png: (a) With the focus in cell 2, the menu of the bar opened: 'Abort / Do not dive', 'Cancel the checklist'. Behind it the list at the same place as 07 (Cell 1 label at y 506-539 px, '10.3 mV', '/ .21: —', the Info from y 748 to 878 px, 'Cell 2' at y 902-935 px, read on the picture: the dump only gives the menu); the field of cell 2 lost its dark border (the focus left it) and the navigation bar is back to its normal look. Right (the list has not moved).
- 09-a-air-menu-closed.png: (a) The menu closed with the back key: every bound identical to 07 (Cell 1 [33,506][90,539], field 1 [112,539][537,627] '10.3', Info [55,764][521,863], Cell 2 [33,902][90,935], field 2 [112,935][537,1061]); no field focused any more (the menu took the focus; it was not given back). '10.3' kept. Right (the list has not moved).
- 10-b-abort-dialog.png: (b) The menu's 'Abort / Do not dive': the dialog 'Abort this checklist?', 'It is recorded as "Aborted / Do not dive" and can no longer be changed.', field 'Reason (optional)', 'Abort / Do not dive', 'Back to the checklist'. Right.
- 11-b-after-abort-at-once.png: (b) 'Abort / Do not dive' touched with the reason 'Invented reason package six' (INVENTED): at once (about 0.6 s) the screen of the unit, and a dark floating line 'The checklist is aborted and is kept in the past checklists.' on two lines, about 16 dp (22 px) from each side and from the navigation bar (drawn at about x 22-548, y 1049-1141 px; the dump gives its container [0,1038][570,1164]). Under it: NO button of its own screen but the lower part of the touchable row 'Cell 1 · Galvanic cell / Manufacture date not entered / Installed 2026-11-11' ([0,963][570,1164], a Button in the dump) and the top of its Info. The navigation bar is free. Right.
- 12-b-after-abort-5s.png: (b) The same about 5 s later: the line is gone; the unit as before ('Start Predive Checklist', 'Past checklists', the notice of the reminders with 'Allow notifications' and 'Not now', 'Cells', 'Cell 1 · Galvanic cell', 'Installed 2026-11-11', its Info). Right.
- 13-b-home-before-run.png: (b) The home screen (back from the unit), before the new run: the unit card 'Invented Package Six Unit', 'Sidewinder', 'Default unit', Draft banner, the three cells each with the Info on the missing manufacture date; 'Start Predive Checklist' [22,1001][548,1089]; 'Add a unit' cut at the bottom edge [22,1111][548,1164]. Right.
- 14-b-cancel-dialog.png: (b) A new run started from the home screen ('Start Predive Checklist'), its menu 'Cancel the checklist': the dialog 'Cancel this checklist?', 'It is deleted and is not recorded.', 'Cancel the checklist', 'Back to the checklist'. Right.
- 15-b-after-cancel-at-once.png: (b) 'Cancel the checklist' touched: at once (about 0.6 s) the home screen and the floating line 'The checklist is cancelled and is not recorded.' on one line (drawn about x 22-548, y 1077-1141 px; dump container [0,1065][570,1164]), above the navigation bar. It LIES OVER the bottom of 'Start Predive Checklist' (button bottom at y 1089 px: about 12 px of it, below its label, are covered) and over the visible top of 'Add a unit' (its label hidden). The label 'Start Predive Checklist' stays readable and most of the button touchable. Wrong, minor (the reviewer's 'Should' 4: the floating line can still lie over the last buttons of a list that ends at the bottom of the screen; it goes by itself or at a touch).
- 16-b-cancel-again-line.png: (b) A third run started from home and cancelled: the same floating line 'The checklist is cancelled and is not recorded.' at once (dump [0,1065][570,1164]). Right (as 15).
- 17-b-line-touched.png: (b) The line touched (at x 285, y 1110, over its text) about 0.6 s after it appeared; picture 0.4 s after the touch: the line is GONE; the home screen as before, 'Start Predive Checklist' and 'Add a unit' whole; the touch opened nothing under it (still home, window focus MainActivity). Right.
- 18-c-run-top.png: (c) A fourth run from home (not cancelled), its header: 'Diver:', 'Date:' '2026-12-09' with the calendar button, 'Time (HH:MM)' '20:37', 'Dive Location:', 'Optional', 'Planned Depth:' 'Value m', 'Planned Set Point:' 'Value bar', 'Today's Dive Number:'. Right.
- 19-c-location-typed.png: (c) 'Invented reef six' (INVENTED) typed in 'Dive Location:' (FOC [22,506][548,594]); the 'Optional' under it went away while it has a value, so 'Planned Depth:' is at [22,616][548,649]. Right.
- 20-c-calendar-open.png: (c) The calendar button of the date touched, the focus in the location: the picker opens at once: 'Select date', 'Wed, Dec 9', 'December 2026', the month with 9 circled (today) and the days after it greyed, 'Cancel', 'OK'. Behind it the location field has lost its dark border (the focus was released) and the navigation bar is back to normal. Right.
- 21-c-calendar-cancelled.png: (c) 'Cancel' of the picker: the run's header exactly as in 19 (every bound the same: location [22,506][548,594] 'Invented reef six', 'Planned Depth:' [22,616][548,649], 'Today's Dive Number:' [22,1023][548,1056]); no field focused; the date unchanged '2026-12-09'; the location kept. Right (the list has not moved; it was at its top).
- 22-d-settings-reminders-before.png: (d) The settings scrolled to the end, before any permission: 'Levels of the cell types', heading 'Cell age reminders' [22,675][548,713], the paragraph [22,724][548,922] 'The application can notify you when a cell nears one of its age limits, if the phone allows its notifications. Notifications are turned on or off in the settings of Android; without them, the warnings stay on the home screen and in the checklist.', the state line 'Notifications are not allowed.' [22,933][548,966], the outlined button 'Allow notifications' [22,977][548,1043], the row 'Notification settings of Android' [0,1054][570,1131] with the open-in-new icon. No refused line. Right.
- 23-e-android-dialog-1.png: (e) 'Allow notifications' touched: Android's dialog 'Allow CCR Checklist to send you notifications?', 'ALLOW', 'DON'T ALLOW' (window focus GrantPermissionsActivity); behind it the button reads 'Asking the phone…' greyed, the state line 'Notifications are not allowed.' and the row unchanged. Right.
- 24-e-after-refusal-1.png: (e) After 'DON'T ALLOW' (dumpsys: 'POST_NOTIFICATIONS: granted=false, flags=[ USER_SET|…]'): the state line 'Notifications are not allowed.' [22,933][548,966], the button 'Allow notifications' [22,977][548,1043] (its label back), and UNDER it the line 'Notifications are still not allowed; they are turned on in the notification settings of Android.' [22,1054][548,1120] (the D81 words); the row 'Notification settings of Android' pushed down to [0,1131][570,1164], cut by the bottom edge (the list kept its scroll offset while the section grew). Right.
- 25-e-after-refusal-1-row.png: (e) The settings scrolled to the end after the refusal: 'Cell age reminders' [22,598][548,636], the paragraph, 'Notifications are not allowed.' [22,856][548,889], 'Allow notifications' [22,900][548,966], the line 'Notifications are still not allowed; they are turned on in the notification settings of Android.' [22,977][548,1043], the row 'Notification settings of Android' [0,1054][570,1131] with its open-in-new icon, whole. Right.
- 26-e-android-dialog-2.png: (e) 'Allow notifications' touched AGAIN: Android shows its dialog a second time ('Allow CCR Checklist to send you notifications?', 'ALLOW', 'DON'T ALLOW'). Behind it: the button reads 'Asking the phone…' greyed, and the line 'Notifications are still not allowed; they are turned on in the notification settings of Android.' is STILL THERE, at the same place as in 25 (text from y about 980 to 1040 px); the row 'Notification settings of Android' with its icon at the same place as in 25 (label at y about 1091 px, row [0,1054][570,1131] in 25; the dump shows only the dialog while it is up, so these are read from the picture). Right (D81: the line stays and the row does not move).
- 27-e-after-allow.png: (e) 'ALLOW' in Android's second dialog (dumpsys: 'POST_NOTIFICATIONS: granted=true, flags=[ USER_SET|…]'): the section: 'Cell age reminders', the paragraph, the state line 'Notifications are allowed.' [22,1010][548,1043], the button 'Allow notifications' and the refused line are GONE, the row 'Notification settings of Android' [0,1054][570,1131] with its icon (the list kept the row at the bottom). Right.
- 28-t-timer-will-alert.png: TIMER: after 'appops set … SCHEDULE_EXACT_ALARM allow' (read back 'SCHEDULE_EXACT_ALARM: allow'), the home key and back through the launcher, 'Continue the checklist': step 26 '26. Perform negative check on air (should hold .18/.19)', 'Not answered', 'Duration: 60 s, maximum.' (the shortest timed step of the Sidewinder list: 60 s; the others are 5 min minimum and the default 3 min), 'Start timer', 'The phone will alert at the end of a timer, also when it is locked or the application is in the background.', '(Longer is not necessary and will damage the diaphragm.)'. No line about refused notifications. Right.
- 29-t-after-end-launcher.png: TIMER: 'Start timer' touched at 20:44:25 UTC, the home key at once; picture about 70 s later: the launcher; in the status bar next to '8:45' the small icon of the application (a box with a tick). Right.
- 30-t-notif-shade.png: TIMER: the shade pulled down ('cmd statusbar expand-notifications'): first 'CCR Checklist • now' with the bell (alerted), 'End of a timer', 'Step 26: 60 s reached.', its icon a box with a tick in a purple disc. dumpsys: 'NotificationRecord(0x002aaeba: pkg=io.github.arnauddupuis.universalccrchecklist … id=2000100026 … importance=4 … channel=timer-end … flags=AUTO_CANCEL … category=alarm vis=PRIVATE)', 'icon=Icon(typ=RESOURCE pkg=io.github.arnauddupuis.universalccrchecklist id=0x7f070067)', 'when=1796849126004' (20:45:26 UTC: 61 s after the start). Right: the timer still alerts.
- 31-200-air-nofocus.png: 200% (font_scale read back '2.0'): the run in progress, step 4 in air, nothing typed in this run, no focus: 'Linearity Worksheet', 'Cell 1' [33,554][131,612], 'MV', field [153,610][537,775] 'mV', 'Required', '/ .21:' [33,781][537,837], 'Actual:', '%:', 'Cell 2' [33,972][131,1030], field 2 [153,1028][537,1164]. Nothing cut sideways. Right.
- 32-200-air-focus-cell1.png: 200%: the field of cell 1 touched (FOC, darker border, black navigation bar): every bound identical to 31 (Cell 1 [33,554][131,612], '/ .21' [33,781][537,837], Cell 2 [33,972][131,1030]). Right.
- 33-200-air-typed-cell1.png: 200%: 10.3 typed in MV of cell 1 (INVENTED, the fixture sidewinder.C1 position 1), focus kept: Cell 1 [33,554][131,612] unchanged, '10.3 mV' [153,610][537,712], '/ .21: —' [33,718][537,781], 'Actual:', '%:', then the Info 'Its manufacture date is missing: the warning from the manufacture date …' from [55,921] (cut by the bottom edge [521,1164]); appeared while typing, as at 100%; 'Required' gone. No judgement of the value. Right.
- 34-200-air-menu-open.png: 200%: with the focus in cell 1, the menu of the bar opened: 'Abort / Do not dive', 'Cancel the checklist' (on two lines, whole). Behind it the list at the same place as 33 (Cell 1 label at y 554-612 px, '10.3 mV', '/ .21: —' at y about 748 px, the Info from y 905 px, read on the picture: the dump gives only the menu); the field lost its focus border. Right.
- 35-200-air-menu-closed.png: 200%: the menu closed with the back key: every bound identical to 33 (Cell 1 [33,554][131,612], field [153,610][537,712] '10.3', '/ .21' [33,718][537,781], Info [55,921][521,1164]); no field focused; '10.3' kept. Right (the list has not moved).
- 36-200-cancel-dialog.png: 200%: the menu's 'Cancel the checklist': the dialog 'Cancel this checklist?', 'It is deleted and is not recorded.', 'Cancel the checklist', 'Back to the checklist', each on two lines, whole. Right.
- 37-200-after-cancel-at-once.png: 200%: 'Cancel the checklist' touched: at once (about 0.6 s) the home screen (scrolled to its top) and the floating line 'The checklist is cancelled and is not recorded.' on two lines (drawn about x 22-548, y 1002-1141 px; dump container [0,991][570,1164]), above the navigation bar, which stays free. It lies over the lower part of the unit card (a touchable Button [22,220][548,1164] in the dump): the end of cell 1's Info and the line 'Cell 2 · Galvanic cell' are hidden; no separate button under it. Right (it goes by itself, see 38); the case of a list scrolled to its end could not be made: the home screen comes back at its top.
- 38-200-after-cancel-5s.png: 200%: the same about 5.6 s later: the line is gone; 'Cell 1 · Galvanic cell' with its Info, 'Cell 2 · Galvanic cell' and the beginning of its Info. Right.
- 39-200-disclaimer-after-clear.png: 200%: after 'adb shell pm clear io.github.arnauddupuis.universalccrchecklist' ('Success'; it ERASES the data: the unit, its cells and its runs are gone; POST_NOTIFICATIONS back to 'granted=false, flags=[ USER_SENSITIVE_WHEN_GRANTED|USER_SENSITIVE_WHEN_DENIED]'), the disclaimer again: 'Universal CCR Checklist', the sentence on four lines, 'Do not show anymore', 'Accept'. Right.
- 40-200-settings-reminders.png: (f) 200%, notifications NOT allowed again (after the pm clear; no unit), the settings scrolled to the end: 'Levels of the cell types', 'Cell age reminders' [22,246][548,306], the paragraph on 9 lines [22,317][548,837] ending 'stay on the home screen and in the checklist.', 'Notifications are not allowed.' [22,848][548,906], the outlined button 'Allow notifications' [22,917][548,983] (66 px = 48 dp high, the full width less 16 dp each side), the row 'Notification settings of Android' on two lines [0,994][570,1131] with the open-in-new icon. No refused line (no ask since the clear). Nothing cut. Right.
- 41-200-button-zoom.png: (f) Crop of 40 (y 900-1000) enlarged 3x with magick (not a screen capture): the label 'Allow notifications' inside its outline; measured on 40: outline from y 917 to 981 px, the glyphs from y 934 to 960 px: about 16 px (12 dp) of room above and 20 px (14 dp) below. Right (the tight button of package 5's picture 48 is corrected).

## Each point, in one word
**3 (a) The worksheet and the focus (04 to 09): right.**
- Touching a field moves nothing (04 and 05).
- The Info "Its manufacture date is missing: the warning from the manufacture date cannot be shown." is **not drawn in the worksheet until a reading of that cell is typed**. With the field empty there is only "Required". When the first reading (10.3, INVENTED) is typed, the Info appears while the focus is still in the field, and Cell 2 moves down 110 px (from y 792 to y 902).
- From then on, these leave the Info and every row in place: touching cell 2 (07), opening the menu (08) and closing it (09).
- No reading that the rules judge was typed. The fixtures of outcomes_test.dart name readings (C1 10.3/10.6/10.9; C3 47.2/48.4/49.6; V8 98.7 and others) but do not say which ones would be judged. No judgement box was shown.

**3 (b) The line after an abort and after a cancel: right, with one minor wrong.**
- After the abort (11), the line floats 16 dp above the navigation bar, over the lower part of the touchable row of cell 1. No button lies under it. It is gone after 5 s (12).
- After a cancel at 100% (15), it covers about 12 px of the bottom of "Start Predive Checklist", below its label, and the visible top of "Add a unit" (minor wrong; it is the reviewer's "Should" 4).
- Touching the line removes it at once and opens nothing under it (17).

**3 (c) The calendar: right.**
- The picker opens and the focus of the location is released (20).
- After Cancel, the list is at the same place and the location is kept (21).

**3 (d) The paragraph: right.** Quoted whole: "The application can notify you when a cell nears one of its age limits, if the phone allows its notifications. Notifications are turned on or off in the settings of Android; without them, the warnings stay on the home screen and in the checklist."

**3 (e) The refusal and the second ask: right.**
- After one refusal (24 and 25), these are shown in this order:
  - "Notifications are not allowed.";
  - the button "Allow notifications";
  - the line "Notifications are still not allowed; they are turned on in the notification settings of Android." [22,977][548,1043];
  - the row [0,1054][570,1131].
- While Android's second dialog is up (26), the line is still there and the row has not moved.
- After ALLOW (27), the state line reads "Notifications are allowed." and the button and the line are gone.

**The timer: right.**
- dumpsys after the allow: `android.permission.POST_NOTIFICATIONS: granted=true, flags=[ USER_SET|USER_SENSITIVE_WHEN_GRANTED|USER_SENSITIVE_WHEN_DENIED]`.
- `appops`: `SCHEDULE_EXACT_ALARM: allow`.
- The timer of step 26 (60 s) was started and the home key pressed. The notification "End of a timer" / "Step 26: 60 s reached." was posted 61 s later (30).
- Quoted from `dumpsys notification --noredact`:
  - `NotificationRecord(0x002aaeba: pkg=io.github.arnauddupuis.universalccrchecklist user=UserHandle{0} id=2000100026 tag=null importance=4 … Notification(channel=timer-end … flags=AUTO_CANCEL color=0x00000000 category=alarm vis=PRIVATE))`
  - `icon=Icon(typ=RESOURCE pkg=io.github.arnauddupuis.universalccrchecklist id=0x7f070067)`
  - `when=1796849126004/1796849126004`
  - `NotificationChannel{mId='timer-end', mName=Timer alerts, … mImportance=4 …}`

**4, at 200%.** `font_scale` was read back as 2.0, and as 1.0 at the end.
- **(a) The worksheet (31 to 35): right.** Cell 1 stays at [33,554][131,612] with no focus, with the focus, and with the menu opened and then closed. The Info appears on typing, as at 100%.
- **The line after a cancel (37 and 38): right.** It lies over the lower part of the unit card and is gone after about 5.6 s. The home screen comes back scrolled to its top, so a list scrolled to its end could not be tried.
- **(f) The settings after `pm clear` (40 and 41): right.**
  - `pm clear` erased the unit, its cells and its runs, and the disclaimer came back.
  - The outlined button "Allow notifications" is [22,917][548,983], 48 dp high. Its text has about 12 dp of room above and 14 dp below.

## WHAT STILL LOOKS WRONG, IN THE ORDER A DIVER WOULD MIND
1. After a cancel at 100% on the home screen, the floating line lies for about 4 to 5 s over the bottom 12 px of "Start Predive Checklist" and over "Add a unit" (15). The label stays readable, a touch removes the line, and it goes by itself. This is the reviewer's "Should" 4.
2. In the worksheet, the Info about the missing manufacture date appears only when the first reading of a cell is typed. The cells below then move down about 110 px while the diver types. Nothing jumps when a field is touched or left.
3. Opening the menu of the bar takes the focus from the field, and closing it does not give the focus back (08 and 09). The list does not move.

## What I could not do, and why
- This device draws no on-screen keyboard. The input method is up, as the black navigation bar with its down arrow shows, but nothing is drawn. So:
  - a drag on the date field with a keyboard up cannot be seen;
  - the effect of a keyboard on the bounds could not be measured.
- While a menu or Android's dialog is up, the uiautomator dump gives only that window. I read the bounds of the list behind it from the pictures (08, 26, 34).
- The line over a list scrolled to its end could not be made: the screens come back at their top.
- No reading that would be judged was typed, because the fixtures do not name one as judged.
- The oxygen step (R42) was not tried. The task did not ask for it.

## The instance stopped
- `gmsaas instances stop 733328b0-5eef-46df-9864-f4499cf2f8f4`: exit 0.
- `gmsaas instances list` afterwards (only "demo-android-16" is left, which is not ours and which I did not touch):
```
UUID                                  NAME             ADB SERIAL    STATE
------------------------------------  ---------------  ------------  --------
d2e32707-e1b8-4ed2-9606-9593fe0f6a9c  demo-android-16  0.0.0.0       RECYCLED
```
- The start and the stop are noted in /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-6/instance.txt.

## git status --short of the checkout at the end
Empty. HEAD is still 317c59d.

## The scratch folder
/tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-6/ (about 71 MB, most of it the package copy). It holds:
- the pictures 01 to 41 and index.md;
- one log per command (1-*, 2-*, 3-*, 4-*, 5-*);
- dumps/, gen/ and the helper scripts.

## Questions for Arnaud
None.
