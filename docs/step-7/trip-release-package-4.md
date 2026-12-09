# Device test of the package built from d16346a (round K6, decision D76)

**Result:** The package is built from d16346a1441451ba845b3c048374bbe9d0414bed. The regenerated checklist files match the checked-in ones byte for byte. The build exits 0. The permissions are the same list as docs/step-7/trip-release-package-3.md, with **no android.permission.INTERNET**. It is signed with the same debug certificate. Letters (a) to (f) are right on the device at the normal text size.

Two things look wrong:
1. **The small icon of the notifications.** The timer notification posts and alerts, but its small icon is a plain disc (filled white in the status bar, a ring in the heads-up and the shade). It is not the check mark.
2. **At 200%, the list moves when the focus is released from a worksheet field.** Opening the menu of the bar with the focus in cell 1 of the worksheet moved the list by 333 px.

The instance I started is stopped. I did not use the advisor tool. Every value I typed is invented.

## Checkout
- Folder: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_6445f2a3-8ce-1
- `git rev-parse HEAD`: d16346a1441451ba845b3c048374bbe9d0414bed, the same at the start and at the end.
- `git status --short`: empty at the start and empty at the end. The build refreshed only ignored paths (`build/`, `.dart_tool/`, …). I changed no tracked file.

## 1. Checklist files regenerated before the build (D70 (a))
- `python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen`: exit 0. It wrote app-texts.json, cell-types.json and sidewinder.json.
- `cmp` with the file of the same name in assets/checklists/: each exits 0. No file is only in assets.
  ```
  cmp app-texts.json exit=0
  cmp cell-types.json exit=0
  cmp sidewinder.json exit=0
  ```
- Logs: 1-generate.log, 1-cmp.log.

## 2. The build
**`flutter build apk --release`:** exit 0. No other build was running (only idle Gradle and Kotlin daemons). Last lines:
```
Running Gradle task 'assembleRelease'...                           41.9s
✓ Built build/app/outputs/flutter-apk/app-release.apk (69.3MB)
```

**build/app/outputs/flutter-apk/app-release.apk:**
- Size: 69272847 bytes
- sha256: 9a1451ec2d0c3d42a7cb7ba520425e9b8f8e57770ffe4fbee49ac113d8e8624e

**`aapt2 dump badging`** (build-tools 36.0.0): exit 0.
- `package: name='io.github.arnauddupuis.universalccrchecklist' versionCode='1' versionName='1.0.0'`, compileSdkVersion='37'
- `minSdkVersion:'34'`, `targetSdkVersion:'36'`
- `application-label:'CCR Checklist'`
- `application: label='CCR Checklist' icon='res/BW.xml'`

**`aapt2 dump permissions`:** exit 0. A `diff` with the log of package 3 is empty: there is no difference and no android.permission.INTERNET.
```
package: io.github.arnauddupuis.universalccrchecklist
uses-permission: name='android.permission.RECEIVE_BOOT_COMPLETED'
uses-permission: name='android.permission.SCHEDULE_EXACT_ALARM'
uses-permission: name='android.permission.VIBRATE'
uses-permission: name='android.permission.POST_NOTIFICATIONS'
permission: io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION
uses-permission: name='io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'
```

**`apksigner verify --print-certs`:** exit 0. I left out the Java warnings about restricted native access. The SHA-256 digest is the same as in trip-release-package-3.md.
```
Signer #1 certificate DN: C=US, O=Android, CN=Android Debug
Signer #1 certificate SHA-256 digest: a95198205ad999f7f152e50013bcd07cbb1efb7cbac7ed6619cf1293dfdbd6c2
Signer #1 certificate SHA-1 digest: 93485c6346dc4cd8ff7416ffe60450aba45c5cfd
Signer #1 certificate MD5 digest: a3a25cf6634b3467d7c220a2df179c26
```

**Copy of the package:** /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-4/universal-ccr-checklist-trip-d16346a1441451ba845b3c048374bbe9d0414bed.apk
- Size: 69272847 bytes
- sha256: 9a1451ec2d0c3d42a7cb7ba520425e9b8f8e57770ffe4fbee49ac113d8e8624e (the same as the build)

## 3. The device
- `gmsaas doctor`: exit 0 ("Authentication OK. Android SDK OK.").
- `gmsaas instances list` before: only `demo-android-16  RECYCLED`, which is not ours and was not touched.
- `gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb trip-dt-package-4 --max-run-duration 120`: exit 0. UUID 531161ae-b7cb-4960-855b-7eada3babd81, listed ONLINE.
- `gmsaas instances adbconnect`: exit 0, serial localhost:45249. `adb devices` shows `localhost:45249 device`.
- `wm dismiss-keyguard` and `svc power stayon true` were run.
- The device is 570x1230 at 220 dpi, about 414 dp wide. font_scale is 1.0.
- `adb install`: exit 0, "Success".
- Invented values:
  - unit: "Invented Package Four Unit"
  - cells: galvanic, installed 2026-11-18
  - location: "Invented Reef Four"
  - readings: the fixtures of integration_test/outcomes_test.dart, 10.3 / 10.6 / 10.9 in air and 47.2 / 48.4 / 49.6 in oxygen
  - abort reason: "Invented reason: the fixture loop leaks"

## INDEX OF THE PICTURES
Folder /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-4/. I looked at every picture with Read. index.md in that folder holds the same text.

- 01-app-list.png: List of applications of the launcher (swipe up from home): 'CCR Checklist' at row 1, column 4, its label cut to 'CCR Che...' by the launcher; the icon: a black (near-black) round icon with a light grey rounded square outline holding a light grey check mark, centred. Right.
- 02-app-list-icon-zoom.png: Crop of 01 enlarged 3x (made with magick from 01, not a screen capture): the black disc, the rounded square outline and the check mark, nothing cut by the circular mask. Right.
- 03-app-info.png: Settings of Android, 'App info': the same icon (black disc, light grey rounded square with a check mark), 'CCR Checklist', 'Archive', 'Uninstall', 'Force stop', 'Notifications' 'Off', 'Permissions' 'No permissions granted', 'Storage & cache' '69.33 MB used in internal storage', 'Mobile data usage' 'No data used'. Right.
- 04-disclaimer.png: First start after install: 'Universal CCR Checklist', 'The application does not replace the manufacturer's procedures or proper rebreather training.', 'Do not show anymore', 'Accept'. Font scale 1.0. Nothing looks wrong.
- 05-add-unit.png: 'Add a unit': Model 'Sidewinder' selected, the Draft banner, Name 'Invented Package Four Unit' (INVENTED), 'Number of cells' '3 cells', 'Create the unit'. Nothing looks wrong (no on-screen keyboard is drawn on this device).
- 06-cell1-filled.png: 'New cell' of 'Unit: Invented Package Four Unit': 'Position 1', 'Galvanic cell' chosen, manufacture date empty, installation date '2026-11-18' typed (INVENTED). Nothing looks wrong.
- 07-unit-cells.png: Unit screen scrolled down: 'Cell 2 · Galvanic cell', 'Manufacture date not entered', 'Installed 2026-11-18', the Info 'Its manufacture date is missing: the warning from the manufacture date cannot be shown.', 'Change the cell'; the same for 'Cell 3'; 'Correct the unit', 'Archive the unit', 'Delete the unit'. The three cells entered (INVENTED date). Nothing looks wrong.
- 08-run-top.png: Run as it opens (from the unit screen, Metric chosen in the first-time dialog): bar 'Predive Checklist', Back, the three dots; '0 / 34'; 'Diver:', 'Date:' '2026-12-09' with the calendar, 'Time (HH:MM)' '17:07', 'Dive Location:' with 'Optional' under it, 'Planned Depth:' 'Value' 'm' 'Optional', 'Planned Set Point:' 'Value' 'bar' 'Optional', 'Today's Dive Number:'. Nothing looks wrong.
- 09-location-typed.png: (a)/(b) Header 'Dive Location:' with 'Invented Reef Four' typed (INVENTED), the focus in it: the 'Optional' line under it is gone; 'Optional' stays under the empty 'Planned Depth:' and 'Planned Set Point:'. Right.
- 10-a-steps-before-sheet.png: (a) The focus still in the header location (black navigation bar: the field holds the focus), the list scrolled down 9 swipes: steps 17 (end) to 23 (start), each 'Not answered', the three dots of each. Before the sheet.
- 11-a-step20-sheet.png: (a) The sheet of step 20 opened from its three dots: 'Step 20', 'Failed', the list dimmed behind it at the same place. Navigation bar white: the focus was released before the sheet. Right.
- 12-a-steps-after-sheet.png: (a) After closing the sheet with the back key, without choosing: the same rows 17 to 23 at the same place (the dump's bounds are identical to 10's), step 20 still 'Not answered', no field focused. Right.
- 13-a-steps-before-menu.png: (a) The focus put back in the header location (no typing), the list scrolled down again: steps 17 to 23, black navigation bar (field focused). Before the menu of the bar.
- 14-a-bar-menu.png: (a) The menu of the bar opened by the three dots: 'Abort / Do not dive', 'Cancel the checklist'; the list behind it at the same place, navigation bar white (focus released). Right.
- 15-a-steps-after-menu.png: (a) After closing the menu with the back key: the same rows 17 to 23 at the same place (bounds identical to 13's), no field focused. Right.
- 16-b-ws-air-two-typed-one-empty.png: (b) Worksheet in air, cells 1 and 2 typed (INVENTED 10.3 and 10.6, the fixtures of integration_test/outcomes_test.dart), the focus in cell 3's empty field: 'Cell 1' 'MV' '10.3 mV' with NO 'Required' under it, '/ .21: —', 'Actual:', '%:', the Info; 'Cell 2' '10.6 mV' with no 'Required', same lines; 'Cell 3' empty focused field, 'Required' cut at the bottom edge. Right.
- 17-b-ws-air-cell3-empty-required.png: (b) The same, scrolled a little: 'Cell 2' '10.6 mV' no 'Required'; 'Cell 3' empty focused field 'mV' with 'Required' under it; '/ .21:', 'Actual:', '%:'; the grey box 'This version of the application does not show the values of column / .21 yet.'; the Info 'The linearity worksheet assumes a correct calibration of the O2 sensors.' Right.
- 18-b-ws-air-three-typed.png: (b) Worksheet in air with the three readings typed (INVENTED 10.3, 10.6, 10.9), the focus moved to step 5's field: 'Cell 1' '10.3 mV' and 'Cell 2' '10.6 mV', no 'Required' under either; '/ .21: —', 'Actual:', '%:'. Cell 3 cut at the bottom (see 19). Right.
- 19-b-ws-air-three-typed-2.png: (b) The same lower: 'Cell 2' '10.6 mV', 'Cell 3' '10.9 mV', no 'Required' under any field; the grey box on column / .21. Right.
- 20-e-timer-no-permission.png: (e) Step 26 before any permission: '26. Perform negative check on air (should hold .18/.19)', 'Not answered', 'Duration: 60 s, maximum.', black 'Start timer', the grey box 'The phone will not sound, vibrate or alert at the end of a timer, also when it is locked or the application is in the background: notifications are not allowed.' with 'Allow notifications', then '(Longer is not necessary and will damage the diaphragm.)', step 27. Right.
- 21-e-android-dialog.png: (e) The dialog of Android after 'Allow notifications': 'Allow CCR Checklist to send you notifications?', 'ALLOW', 'DON'T ALLOW'. Right.
- 22-e-timer-notif-only.png: (e) After 'ALLOW': the box now reads 'The phone will not alert at the end of a timer when it is locked or the application is in the background: alarms at an exact time are not allowed.' with 'Allow exact alarms'. Right (exact alarms still refused).
- 23-e-timer-will-alert.png: (e) After 'appops set ... SCHEDULE_EXACT_ALARM allow' (read back 'SCHEDULE_EXACT_ALARM: allow'), HOME and back through the launcher: under 'Start timer' the plain line without box or icon 'The phone will alert at the end of a timer, also when it is locked or the application is in the background.', once. Right.
- 24-e-timer-running.png: (e) Timer of step 26 started: '0:58 left', the bar, 'Stop', the line 'The phone will alert at the end of a timer, also when it is locked or the application is in the background.' still under it. Right.
- 25-e-notif-statusbar.png: Reviewer's point 1: application left with HOME at once, the timer ended (dumpsys: posted 56 s later, channel 'timer-end', importance 4, category alarm, icon resource 0x7f0c0000 = mipmap/ic_launcher). Heads-up 'End of a timer • now' with the bell 'Alerted', 'Step 26: 60 s reached.'; the small icon of the status bar is a FILLED WHITE DISC, the icon of the heads-up a plain ring: no check mark. The notification posts and alerts: right. Its small icon: WRONG (a plain disc/ring).
- 26-e-notif-shade.png: The shade pulled down: 'CCR Checklist • now' (bell), 'End of a timer', 'Step 26: 60 s reached.'; its small icon a plain ring (purple tint), not the check mark. Small icon WRONG as in 25.
- 27-e-notif-small-icon-zoom.png: Crop of 25 enlarged 4x (magick): the filled white disc next to 'CCR Checklist' in the status bar, the ring in the heads-up. WRONG: the shape of the icon is lost.
- 28-e-notif-shade-icon-zoom.png: Crop of 26 enlarged 4x (magick): the ring next to 'CCR C...'. WRONG as above.
- 29-e-after-timer-end.png: Back in the application after the end: 'Time reached: 1:00.', 'Run again', the will-alert line still under it; the status bar keeps the notification as a small grey filled disc at the top left. Right (except the small icon, see 25).
- 30-c-ws-oxygen-1.png: (c) Worksheet in oxygen (step 30), INVENTED readings 47.2, 48.4, 49.6 (fixtures of outcomes_test.dart), the focus moved to step 29's field: 'Cell 1' 'Actual' '47.2 mV', 'MV: 10.3 mV', '/ .21: —', '%: 96.23'; 'Cell 2' '48.4 mV', 'MV: 10.6 mV', '/ .21: —', '%: 95.88'; the percent sign once (in the label only), the MV lines keep 'mV'; no 'Required'. The dump's spoken labels: 'Cell 1, column %: 96.23%'. Right.
- 31-c-ws-oxygen-2.png: (c) The same lower: 'Cell 3' '49.6 mV', 'MV: 10.9 mV', '/ .21: —', '%: 95.55'; the grey box on column / .21. Right.
- 32-d-abort-dialog.png: (d) Menu of the bar, 'Abort / Do not dive': the dialog 'Abort this checklist?', 'It is recorded as "Aborted / Do not dive" and can no longer be changed.', 'Reason (optional)', black 'Abort / Do not dive', outlined 'Back to the checklist'. The list behind stays at the oxygen worksheet (no jump). Right.
- 33-d-abort-reason-typed.png: (d) The abort dialog with the reason 'Invented reason: the fixture loop leaks' typed (INVENTED, the fixture of outcomes_test.dart).
- 34-d-after-abort-at-once.png: (d) Under a second after 'Abort / Do not dive': the unit screen 'Invented Package Four Unit', 'Sidewinder', '3 cells', the Draft banner, 'Start Predive Checklist', 'Past checklists', the cells; at the bottom a dark SnackBar 'The checklist is aborted and is kept in the past checklists.' over the end of the screen, the navigation bar greyed under it. Right (the SnackBar covers cell 2's lines while it shows).
- 35-d-after-abort-5s.png: (d) About 5 s later: the same unit screen, the line is gone by itself; cell 2 visible again. Right.
- 36-d-cancel-dialog.png: (d) A new run started from the home screen ('Start Predive Checklist on Invented Package Four Unit'), its menu of the bar, 'Cancel the checklist': dialog 'Cancel this checklist?', 'It is deleted and is not recorded.', black 'Cancel the checklist', outlined 'Back to the checklist'. Right.
- 37-d-after-cancel-at-once.png: (d) Under a second after 'Cancel the checklist': the home screen 'CCR Checklist', 'Your units', 'Invented Package Four Unit', 'Sidewinder', 'Default unit', the Draft banner, the cells' Info, 'Start Predive Checklist'; a dark SnackBar 'The checklist is cancelled and is not recorded.' at the bottom over 'Add a unit'. Right.
- 38-d-after-cancel-5s.png: (d) About 5 s later: the same home screen, the line gone, 'Add a unit' visible again. Right.
- 39-f-app-switcher.png: (f) The app switcher: above the card of the application the same icon (black disc, light grey rounded square with a check mark); the card shows the home screen. Right.
- 40-200-home.png: 200%: font_scale 2.0 (read back '2.0'); the home screen: 'CCR Checklist', 'Your units', the unit card with its name on two lines, the Draft banner and the Info at large size; nothing cut sideways. Nothing looks wrong.
- 41-200-run-top.png: 200%: the new run as it opens: bar 'Predive Checklist', '0 / 34', 'Diver:', 'Date:' '2026-12-09', 'Time (HH:MM)' '17:18', 'Dive Location:' with 'Optional', 'Planned Depth:' 'Value' 'm' 'Optional', 'Planned Set Point:'; nothing cut sideways. Nothing looks wrong.
- 42-200-ws-air-one-typed.png: 200%: step 4 'Turn on computer, note millivolts and fill in column 1 and 2 of Linearity Worksheet' 'Not answered', 'Linearity Worksheet', 'Cell 1' 'MV' '10.3 mV' (INVENTED) focused, no 'Required' under it, '/ .21: —', 'Actual:'. Nothing cut sideways. Right.
- 43-200-ws-air-one-typed-2.png: 200%: lower: 'Cell 1' '10.3 mV' no 'Required', '/ .21: —', 'Actual:', '%:'; 'Cell 2' empty with 'Required' under it, '/ .21:', 'Actual:', '%:'; 'Cell 3' empty. Right.
- 44-200-timer-will-alert.png: 200%: step 26 '26. Perform negative check on air (should hold .18/.19)', 'Not answered', 'Duration: 60 s, maximum.', 'Start timer' (text fits in the button), the line 'The phone will alert at the end of a timer, also when it is locked or the application is in the background.' whole on five lines, then '(Longer is not necessary ...' cut at the bottom edge. Black navigation bar: cell 1's field still holds the focus. Right.
- 45-200-cancel-dialog.png: 200%: with the focus still in the worksheet's cell 1 (10.3 typed), menu of the bar, 'Cancel the checklist': dialog 'Cancel this checklist?', 'It is deleted and is not recorded.', 'Cancel the checklist', 'Back to the checklist', each on two lines, nothing cut. BUT behind the dialog the list has MOVED: step 26 was at the top (y 200 in the dump of 44), it is now lower (see 46).
- 46-200-back-to-checklist.png: 200%: after 'Back to the checklist': step 26's row is at y 533 instead of 200: the list moved 333 px when the menu released the focus. WRONG ((a) at 200% from a worksheet field): see 47 for the cause measured.
- 47-200-cell1-after-release.png: 200%: scrolled up to cell 1: now that its field has no focus, the Info 'Its manufacture date is missing: the warning from the manufacture date cannot be shown.' is drawn under cell 1 (y 663 to 952): it was not drawn while the field had the focus (43). Its height with its margins matches the 333 px shift: the Info appearing above, when the focus is released, pushes the list down. Observation, the code was not read.
- 48-200-after-cancel.png: 200%: after 'Cancel the checklist': the home screen (scrolled where it was), 'Start Predive Checklist', 'Add a unit', 'Checklists of the application', 'Sidewinder', the Draft banner; the dark SnackBar 'The checklist is cancelled and is not recorded.' on two lines at the bottom. Right.

## Letter by letter
- **(a) Right at 100%.**
  - With the focus in the header "Dive Location:" ("Invented Reef Four" typed), I scrolled down to steps 17 to 23.
  - I opened the ⋮ of step 20 (sheet "Step 20" / "Failed") and closed it with back. Before and after, the same rows are at the same place: the uiautomator bounds are identical (10, 11, 12).
  - The menu of the bar ("Abort / Do not dive", "Cancel the checklist"), opened and closed the same way, gives the same result (13, 14, 15).
  - Each time the focus was released: the navigation bar turned from black to white.
  - **At 200%, from a worksheet field: wrong.** The list moved 333 px when the menu of the bar released the focus of cell 1 (44 → 46). Cell 1's Info "Its manufacture date is missing…" is not drawn while the field has the focus, and is drawn once the focus goes. Its height matches the shift (43, 47). This is an observation only: I did not read the code.
  - At 100% the same mechanism should move the list by the height of that Info box. I did not try it at 100% from a worksheet field.
- **(b) Right.**
  - Air worksheet: "10.3 mV" and "10.6 mV" have no "Required" under them. The empty cell 3 shows "Required" (16, 17).
  - With all three typed (10.9 in cell 3) and the focus in step 5's field, no "Required" shows (18, 19).
  - The header "Dive Location:" loses "Optional" once filled (09).
  - At 200% it is the same (42, 43).
- **(c) Right.**
  - "%: 96.23", "%: 95.88", "%: 95.55": the percent sign is shown once, in the label.
  - The "MV: 10.3 mV" lines keep "mV".
  - The spoken label in the dump is "Cell 1, column %: 96.23%" (30, 31).
- **(d) Right.**
  - **Abort:** the unit screen comes with "The checklist is aborted and is kept in the past checklists." It is gone about 5 s later (34, 35). The SnackBar covers the bottom of the screen while it shows.
  - **Cancel** of a new run started from the home screen: "The checklist is cancelled and is not recorded." It is gone about 5 s later (37, 38).
  - At 200% the cancel line shows on two lines (48).
- **(e) Right.**
  - Before any permission, the grey box reads "The phone will not sound, vibrate or alert at the end of a timer, also when it is locked or the application is in the background: notifications are not allowed." with "Allow notifications" (20).
  - The Android dialog appears (21).
  - With notifications allowed but not exact alarms, the box reads "…alarms at an exact time are not allowed." with "Allow exact alarms" (22).
  - After the appops allow and leaving and coming back, the plain line "The phone will alert at the end of a timer, also when it is locked or the application is in the background." is shown once (23). It is still there while the timer runs and after it ends (24, 29), and at 200% (44).
- **(f) The launcher icon: right.**
  - In the app list, App info and the app switcher, the icon is a near-black disc with a light grey rounded square outline holding a check mark, centred and not cut (01, 02, 03, 39). There is no text and no other mark.
  - **The small icon of the notifications: wrong.** It is drawn as a plain filled white disc in the status bar and a plain ring in the heads-up and the shade (25 to 28). The notification names `mipmap/ic_launcher` as its icon (resource 0x7f0c0000).
  - The notification itself is right: "End of a timer" / "Step 26: 60 s reached.", importance 4, category alarm, marked "Alerted".

## WHAT STILL LOOKS WRONG, IN THE ORDER A DIVER WOULD MIND
1. **The timer notification's small icon is a featureless disc or ring** (25 to 28). At the end of a timer, the diver sees no check mark and cannot tell which application posted it. The text "End of a timer" / "Step 26: 60 s reached." is right, and so is the alert. The reviewer's later item 2 and the K7 brief already plan a small icon of their own.
2. **At large text sizes, the list moves under the diver's eyes when a worksheet field loses the focus** (45 to 47). The cause seen is that the cell's Info box appears only after the focus leaves. At 200% the move is 333 px.
3. **The abort and cancel SnackBars cover the bottom of the screen for about 4 s** (34, 37), as the reviewer noted.

## What I could not do, and why
- **No on-screen keyboard.** This device draws none: I typed with `adb shell input text`. So the "keyboard closes" part of (a) is judged by the release of the focus (the navigation bar turns from black to white, and no dump node is FOC), not by a keyboard.
- **(g) was not asked of me** (it needs a screen reader). The uiautomator dumps show the spoken labels as single nodes, for example "Cell 1, column / .21: empty" and "Cell 1, column %: 96.23%".
- **Not done from the reviewer's list:**
  - a cell reminder notification;
  - the themed icon;
  - the timer with the screen locked: I left the application with HOME, I did not lock the screen;
  - the calendar and the drag on the date field;
  - landscape;
  - a completed run;
  - the past checklists after the abort.
- **Picture 02 and the zoom pictures 27 and 28 are crops** made with magick from the screen captures, not captures themselves.

## The instance
- I started one instance: 531161ae-b7cb-4960-855b-7eada3babd81, named trip-dt-package-4.
- I put font_scale back to 1.0 and read it back as "1.0".
- `gmsaas instances stop 531161ae-b7cb-4960-855b-7eada3babd81`: exit 0.
- `gmsaas instances list` after:
```
UUID                                  NAME             ADB SERIAL    STATE
------------------------------------  ---------------  ------------  --------
d2e32707-e1b8-4ed2-9606-9593fe0f6a9c  demo-android-16  0.0.0.0       RECYCLED
```
- Ours is gone. demo-android-16 is not ours and was not touched.
- Record of the start and stop: /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-4/instance.txt

## Git at the end
- `git status --short` of the checkout: empty.
- HEAD: d16346a1441451ba845b3c048374bbe9d0414bed.

## Files written
Everything is in /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-4/:
- index.md, instance.txt
- the logs: 1-generate.log, 1-cmp.log, 2-build-release.log, 2-badging.log, 2-permissions.log, 2-apksigner.log, 3-doctor.log, 3-list-before.log, 3-start.log, 3-adbconnect.log, 3-install.log, 3-launch.log, 4-font-scale-2.log, 4-font-scale-1.log, 5-stop.log, 5-list-after.log
- gen/, dumps/, the helper scripts copied from dt-trip-package-3, the 48 pictures and the APK copy

Nothing else was written under /tmp, apart from the tool's own task output.

## Questions for Arnaud
None.
