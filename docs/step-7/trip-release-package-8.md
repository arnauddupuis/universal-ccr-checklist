# Device test of the trip package 8 (commit 560796d, wave 1 of M5/M7 merged)

## Results to read first
- **Installing over his package worked.** Android accepted `adb install -r` of the new package over 23bffec ("Success"). The unit, its three cells, the run in progress, the location and the three readings were all still there. POST_NOTIFICATIONS was still granted.
- **The timer still alerts after the install over.** A notification was posted both times, once with the app in the background and once with the screen asleep.
- **The permissions are the same as for package 7.** There is no android.permission.INTERNET, and the signer is the same.
- **One difference from the report of task B.** After "Go to the positive check", setting the clock 7 h later again and coming back did NOT bring the box back. Its "FOR THE DEVICE TESTER" step 5 says it should. The device follows decision 4 of the same report: no new offer until the run screen is opened again. Details in point 7 (e).
- **I stopped the instance and checked the stop.** The checkout is unchanged.

## Checkout
- Path: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d
- `git rev-parse --short HEAD` gave 560796d (full: 560796d657d01da3a105ffeac26243f5329a592d).
- `git status --short` was empty before and is empty at the end.
- The build wrote only to paths git ignores: build/, .dart_tool/ and android/ files listed as `!!`. I changed no tracked file.
- The main checkout /home/arnaud/Code/universal-ccr-checklist: I only read build/trip/universal-ccr-checklist-trip-23bffec.apk. `git status --short` there is empty.

## 1. Checklist files generated again before the build (D70 (a))
- `python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen` exited 0. It wrote app-texts.json, cell-types.json and sidewinder.json.
- `cmp` with assets/checklists/ gave "same" for all three files, each with exit 0.
- Logs: 1-generate.log and 1-cmp.log.

## 2. The build
- `flutter build apk --release` exited 0. Last lines:
  ```
  Running Gradle task 'assembleRelease'...                           53.8s
  ✓ Built build/app/outputs/flutter-apk/app-release.apk (69.7MB)
  ```
- The package build/app/outputs/flutter-apk/app-release.apk:
  - Size: 69748739 bytes.
  - sha256: `7933887452700cd2fada104bcc02b92704dd1ce1945852135e5c68c5af2d962a`
- **The copy:** /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-8/universal-ccr-checklist-trip-560796d.apk
  - Size: 69748739 bytes.
  - sha256: `7933887452700cd2fada104bcc02b92704dd1ce1945852135e5c68c5af2d962a` (the same).
- **`aapt2 dump badging`** (build-tools 36.0.0), exit 0:
  - `package: name='io.github.arnauddupuis.universalccrchecklist' versionCode='1' versionName='1.0.0'`
  - `minSdkVersion:'34'`, `targetSdkVersion:'36'`
  - `application-label:'CCR Checklist'`
- **`aapt2 dump permissions`**, exit 0. `diff` with the permissions log of package 7 is empty, and `grep -c INTERNET` gives 0:
  ```
  package: io.github.arnauddupuis.universalccrchecklist
  uses-permission: name='android.permission.RECEIVE_BOOT_COMPLETED'
  uses-permission: name='android.permission.SCHEDULE_EXACT_ALARM'
  uses-permission: name='android.permission.VIBRATE'
  uses-permission: name='android.permission.POST_NOTIFICATIONS'
  permission: io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION
  uses-permission: name='io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'
  ```
- **`apksigner verify --print-certs`**, exit 0. The SHA-256 digest is the same as in trip-release-package-7.md:
  - `Signer #1 certificate DN: C=US, O=Android, CN=Android Debug`
  - `Signer #1 certificate SHA-256 digest: a95198205ad999f7f152e50013bcd07cbb1efb7cbac7ed6619cf1293dfdbd6c2`

## Device commands
- `gmsaas doctor` exited 0: "Authentication OK. Android SDK OK."
- The list before the start showed only demo-android-16, RECYCLED. It is not ours and I did not touch it.
- `gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb trip-dt-package-8 --max-run-duration 120` exited 0. It gave `ea771481-88ea-4886-8f36-c17d1dd63085`, and `instances get` showed it ONLINE.
- `adbconnect` exited 0 and gave localhost:35079. `adb devices` showed `localhost:35079 device`.
- The device: Android 16, 570x1230 px at 220 dpi.
- I ran `wm dismiss-keyguard` and `svc power stayon true`. The instance id is in instance.txt of the scratch folder.

## 3. His package first, then the new one over it
- **The old package.** /home/arnaud/Code/universal-ccr-checklist/build/trip/universal-ccr-checklist-trip-23bffec.apk has sha256 `8a1324e51c8ee5cce250c588bc01b99b6c4aa88d49c400cbc3dc02099c117064`, as expected. `adb install -r` gave "Performing Streamed Install / Success".
- **What I did in it** (every value is INVENTED):
  - Accepted the disclaimer.
  - Added the unit "Invented Package Eight Unit" (Sidewinder, 3 cells).
  - Entered three galvanic cells with no manufacture date, installed 2026-11-18.
  - Started "Predive Checklist" from the unit and chose Metric.
  - Typed the location "Invented Reef Eight", and air readings 10.3, 10.6 and 10.9 at step 4.
  - At step 26, used "Allow notifications" and Android's "ALLOW". POST_NOTIFICATIONS showed `granted=true, flags=[ USER_SET|…]`.
  - Ran `appops set … SCHEDULE_EXACT_ALARM allow` (read back `SCHEDULE_EXACT_ALARM: allow`), left the app and came back.
  - Left the run in progress with the home key.
- **The install over.** `adb install -r universal-ccr-checklist-trip-560796d.apk` gave:
  ```
  Performing Streamed Install
  Success
  ```
  - dumpsys gave `firstInstallTime=2026-12-10 01:24:16` and `lastUpdateTime=2026-12-10 01:30:39`.
  - POST_NOTIFICATIONS still showed `granted=true, flags=[ USER_SET|USER_SENSITIVE_WHEN_GRANTED|USER_SENSITIVE_WHEN_DENIED]`.
  - SCHEDULE_EXACT_ALARM was still `allow`.
- **What was kept:**
  - At start the disclaimer showed again, because "Do not show anymore" was never ticked. After "Accept" the app opened the run by itself at step 4, with Cell 1 10.3 and Cell 2 10.6.
  - Cell 3 was 10.9, and the location "Invented Reef Eight" was kept.
  - The home screen said "Checklist in progress: Predive Checklist, Invented Package Eight Unit, 2026-12-10", with "Continue the checklist".
  - The unit said "A checklist is in progress on this unit: Predive Checklist, 2026-12-10.", with the grey box "A checklist is in progress on this unit. Until it is completed, aborted or cancelled, its cells, its number of cells and its options cannot be changed, and the unit cannot be archived or deleted."
  - The three cells were still "Galvanic cell / Manufacture date not entered / Installed 2026-11-18".

## Index of the pictures (index.md, whole)
Folder: /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-8/. Every value typed is INVENTED.

- 01-old-disclaimer.png: OLD package 23bffec, new installation, font_scale 1.0, first start: 'Universal CCR Checklist', 'The application does not replace the manufacturer's procedures or proper rebreather training.', 'Do not show anymore', 'Accept'. Right.
- 02-old-home.png: OLD package: home screen before any unit: 'CCR Checklist', 'Your units', 'No unit yet.', 'Add a unit', 'Checklists of the application', 'Sidewinder', orange 'Draft, not validated: do not use it for a dive', 'Predive Checklist' / 'Checklist' (no chevron in the old package). Right.
- 03-add-unit.png: OLD package: 'Add a unit': 'Model', 'Sidewinder' chosen, Draft notice, 'Name' field empty, 'Number of cells' '3 cells', 'Create the unit'. The name 'Invented Package Eight Unit' (INVENTED) then typed. Right.
- 04-new-unit.png: OLD package: the new unit: 'Invented Package Eight Unit', 'Sidewinder', '3 cells', Draft notice, 'Checklists', 'Start Predive Checklist', 'Past checklists', 'Cells', 'Cell 1: not entered' 'Enter the cell' (and 2, 3), 'Correct the unit'. Right.
- 05-old-cell1-filled.png: OLD package: the form 'New cell' of 'Invented Package Eight Unit' (INVENTED name), 'Position 1', 'Galvanic cell' chosen, 'Manufacture date, optional' left EMPTY, 'Installation date, optional' 2026-11-18 (INVENTED). Saved; cells 2 and 3 entered the same way. Right.
- 06-old-unit-three-cells.png: OLD package: the unit scrolled to its cells: 'Cell 1 · Galvanic cell', 'Manufacture date not entered', 'Installed 2026-11-18' (INVENTED), blue 'Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.', 'Change the cell'; the same for cells 2 and 3. Right.
- 07-old-run-top.png: OLD package: 'Start Predive Checklist on Invented Package Eight Unit', the dialog 'Metric or Imperial' answered 'Metric': the new run: '0 / 34', 'Diver:', Date 2026-12-10, Time 01:26, 'Dive Location:' empty, 'Planned Depth:' 'Value m' 'Optional', 'Planned Set Point:' 'Value bar', 'Today's Dive Number:'. Right.
- 08-old-air-three.png: OLD package, run in progress: location 'Invented Reef Eight' typed in the header (INVENTED); step 4 'Linearity Worksheet' in air: Cell 1 10.3, Cell 2 '10.6 mV', Cell 3 '10.9' with the focus (INVENTED, the fixtures of integration_test/outcomes_test.dart); '/ .21: —', 'Actual:', '%:', blue Info under each cell. Right.
- 09-old-timed-step.png: OLD package: step 26 '26. Perform negative check on air (should hold .18/.19)', 'Duration: 60 s, maximum.', 'Start timer', grey box 'The phone will not sound, vibrate or alert at the end of a timer, ... notifications are not allowed', 'Allow notifications', then the note '(Longer is not necessary and will damage the diaphragm.)' at its OLD place [55,853][548,919] (starts at x 55, under the box column). Right (old package).
- 10-old-android-dialog.png: OLD package: Android's dialog 'Allow CCR Checklist to send you notifications?', 'ALLOW', 'DON'T ALLOW'. 'ALLOW' touched. Right.
- 11-old-timer-will-alert.png: OLD package: after 'ALLOW' (POST_NOTIFICATIONS granted=true, USER_SET), 'appops set ... SCHEDULE_EXACT_ALARM allow' (read back 'SCHEDULE_EXACT_ALARM: allow'), home key and back through the launcher: step 26, 'Duration: 60 s, maximum.', 'Start timer', 'The phone will alert at the end of a timer, also when it is locked or the application is in the background.', the note at its old place [55,597][548,663]. Right.
- 12-old-run-top.png: OLD package: top of the run in progress: '0 / 34', 'Diver:' empty, Date 2026-12-10, Time 01:26, 'Dive Location:' 'Invented Reef Eight' (INVENTED). Right.
- 13-old-unit-in-progress.png: OLD package: the unit: 'A checklist is in progress on this unit. Until it is completed, aborted or cancelled, its cells, its number of cells and its options cannot be changed, ...', 'Checklists', 'A checklist is in progress on this unit: Predive Checklist, 2026-12-10.', 'Continue the checklist', 'Past checklists'. Right.
- 14-old-home-in-progress.png: OLD package: home screen: 'Checklist in progress: Predive Checklist, Invented Package Eight Unit, 2026-12-10', 'Continue the checklist', 'Your units', the unit card 'Invented Package Eight Unit', 'Sidewinder', 'Default unit', the Draft banner, the three cells each with the blue Info. Right.
- 15-new-first-screen.png: NEW package 560796d installed over (adb install -r: 'Success'), first start: the disclaimer again ('Do not show anymore' was not ticked in the old package), 'Accept'. Right.
- 16-new-run-reopened.png: NEW package, after 'Accept': the application opens the run in progress by itself at step 4: '0 / 34', '4. Turn on computer, note millivolts and fill in column 1 and 2 of Linearity Worksheet', 'Not answered', Cell 1 '10.3 mV', Cell 2 '10.6 mV' kept (INVENTED). No box of the offer (last change a few minutes ago). Right.
- 17-new-run-top.png: NEW package: top of the run kept: '0 / 34', 'Diver:' empty, Date 2026-12-10, Time 01:26, 'Dive Location:' 'Invented Reef Eight' (INVENTED). No box. Cell 3 '10.9' also kept (dump n1). Right.
- 18-new-home-in-progress.png: NEW package: home screen after the back key from the run: 'Checklist in progress: Predive Checklist, Invented Package Eight Unit, 2026-12-10', 'Continue the checklist', 'Your units', the unit card ('Invented Package Eight Unit', 'Sidewinder', 'Default unit', Draft banner, the three cells with the blue Info). The same as the old package (14). Right.
- 19-new-unit-in-progress.png: NEW package: the unit: 'Invented Package Eight Unit', 'Sidewinder', '3 cells', Draft banner, grey box 'A checklist is in progress on this unit. Until it is completed, aborted or cancelled, its cells, its number of cells and its options cannot be changed, and the unit cannot be archived or deleted.', 'Checklists', 'A checklist is in progress on this unit: Predive Checklist, 2026-12-10.', 'Continue the checklist', 'Past checklists', 'Cells', 'Cell 1 · Galvanic cell / Manufacture date not entered / Installed 2026-11-18'. Right.
- 20-new-step26-before-timer.png: NEW package, task A + timer: step 25 '... Not answered', the section text 'This pre-dive check should be done after your unit has been assembled, ...', step 26 '26. Perform negative check on air (should hold .18/.19)' text [121,550][427,673], 'Not answered', 'Duration: 60 s, maximum.' [143,684][526,717], 'Start timer' [143,728][303,816], 'The phone will alert at the end of a timer, also when it is locked or the application is in the background.' [143,827][526,926], the note '(Longer is not necessary and will damage the diaphragm.)' NOW at [143,959][548,1025] (starts at x 143, right of the step text at x 121, aligned with the timer lines; before: x 55, picture 11). Nothing cut. Right.
- 21-new-notif-shade.png: NEW package, timer after the install over: 'Start timer' of step 26 touched at 01:33:42 UTC, the home key at once; ~75 s later the shade ('cmd statusbar expand-notifications'): first 'CCR Checklist • now' with the bell, 'End of a timer', 'Step 26: 60 s reached.', icon a box with a tick. dumpsys: importance=4, channel=timer-end, category=alarm, when 01:34:43 UTC (61 s after the start). Right: the timer still alerts.
- 22-new-step26-ended.png: NEW package: back in the run after the end: step 26 'Duration: 60 s, maximum.', 'Time reached: 1:00.', 'Run again', the alert line, the note at [143,1003][548,1069]. Right.
- 23-new-after-wake.png: NEW package, timer with the screen asleep: 'Run again' at 01:35:20 UTC, KEYCODE_SLEEP at once (dumpsys power 'mWakefulness=Asleep' 3 s later and still at 70 s); the notification posted while asleep: importance=4, channel=timer-end, 'End of a timer', 'Step 26: 60 s reached.', seen=false, when 01:36:21 UTC (61 s); then KEYCODE_WAKEUP and 'wm dismiss-keyguard': the run, step 26 'Time reached: 1:00.', 'Run again'; the app's icon (box with a tick) in the status bar. Right.
- 24-home-checklists-row.png: Task D: home screen scrolled to its end: 'Add a unit', 'Checklists of the application', 'Sidewinder', orange 'Draft, not validated: do not use it for a dive', the row 'Predive Checklist' / 'Checklist' [0,1032][570,1131], a button, now WITH a chevron on the right (the old package had none, picture 02). No version on the row. Right.
- 25-about.png: Task D: the About screen: bar 'Back', 'About'; 'Predive Checklist' [22,132][548,171]; 'Checklist' [22,176][548,209]; orange 'Draft, not validated: do not use it for a dive'; 'Version 1' [22,341][548,374]; 'Made from these documents'; 'Protec Sidewinder Checklist (Adapted from Edd Sorenson)' / 'This document prints no revision.'; 'Predive Checklist, ORCA SPIRIT ‐ SPIRIT LTE ‐ SPIRIT SIDEWINDER MANUAL' / 'Revision: MSL 72.161 Jetsam/Orca Spirit manual R.5'. Each line matches assets/checklists/sidewinder.json (version 1, madeFrom PROTEC, KISS; PROTEC revision nonePrinted; KISS revision as printed). Nothing cut. Right.
- 26-about-back-home.png: Task D: the back key from About: the home screen at the same scrolled place, the row 'Predive Checklist' / 'Checklist' with its chevron. Right.
- 27-noteA-air-R50.png: Task A, note under the step of the readings in air (R50 under step 4, R11): the end of the step-4 worksheet (cell 3 blue Info, grey 'This version of the application does not show the values of column / .21 yet.', blue 'The linearity worksheet assumes a correct calibration of the O2 sensors.', blue 'This result is the linearity of the cell up to 1.0 bar at the surface. ...'), then the note 'Range of the KISS manual in air: 9 to 13 mV' [143,779][548,845] (starts at x 143; the text of step 4 starts at x 121, [121,633][427,790] in the dump of the run, far above, out of this picture since the worksheet lies between), then step 5 '5. Analyse O2 cylinder: ____% O2' [121,867]. Whole, on two lines, nothing cut. Right as the report says (x 143 = one level in from the step text); see the report for the distance from its step.
- 28-noteC-oxy-R51.png: Task A, note under the step of the readings in oxygen (R51 under step 30, R42): the end of the step-30 worksheet (grey '/ .21' box, the two blue boxes at x 55), then the note 'Good sensors should be in the range of 35‐ 60 mV at sea level in 100% oxygen.' [143,709][548,808] on three lines (starts at x 143; step 30's text is [121,672][427,928] when scrolled to it, several screens above: the three cells of the worksheet lie between), then step 31 '31. Perform positive check. Check that cells maintain above 1.00' [121,830], 'Duration: 3 min, minimum.', 'This is the default duration.', 'Start timer'. Nothing cut. Right.
- 29-step30-top.png: Task A: step 30 itself: '30. Open mouthpiece slightly, flush with oxygen. Monitor cells for smooth, even increases. Calibrate if necessary. Fill column 3 and 4 of Linearity worksheet' [121,672][427,928], 'Not answered', 'Linearity Worksheet', 'Cell 1' 'Actual' field empty 'Required'. Its note (28) comes after the three cells of the worksheet. Right.
- 30-step4-top.png: Task A: step 4 itself: the per-cell lines of step 3 above ('Cell 2: 0 months, installed on 2026-11-18', ...), then '4. Turn on computer, note millivolts and fill in column 1 and 2 of Linearity Worksheet' [121,609][427,766], 'Not answered', 'Linearity Worksheet', 'Cell 1' '10.3 mV'. Its note (27) comes after the three cells and the three boxes of the worksheet. Right.
- 31-B-top-no-box.png: Task B: top of the run, last change at 01:35 UTC ('Run again'), now 01:46: NO box; '0 / 34', then 'Diver:' [22,187][548,275] directly. Right.
- 32-B-a-box.png: Task B (a): clock +7 h (01:46 -> 08:46 UTC by 'cmd alarm set-time'), home key before, back through the launcher, the run shown: a blue info box under '0 / 34', above the list, drawn y about 176-412 (text [44,193][532,292], buttons [139,308][415,396] and [426,308][532,396]); the list starts at y 424 (was 165), 'Diver:' at [22,446][548,534] (was [22,187]): 'This checklist was last changed 6 h ago or more. The earlier ticks stay as they are. The positive check can be done again.', tonal 'Go to the positive check', text button 'Not now'. About 236 of the 999 px under the bar (24 %). No Android dialog. Right.
- 33-B-b-after-notnow.png: Task B (b): after 'Not now': the box is gone; the rows at the SAME place: 'Diver:' [22,446][548,534] (before [22,446][548,534]), Date [22,556][449,644], Time [22,655][548,743], 'Dive Location:' [22,765][548,853] (all equal to 32); an EMPTY band from y 165 to about 440 (about 280 px, 28 % of the list) above 'Diver:', as the correction report of B says (the band at the top of the list). No write. Right (nothing moved); the empty band is noted below.
- 34-B-b-box-back.png: Task B (b): back key (to the home screen), 'Continue the checklist': the run opens again at step 4 and the box is BACK, at the same place ([44,193][532,292], buttons y 308-396), the list from y 424: step 4 box [22,435][110,523], 'Linearity Worksheet', Cell 1 '10.3 mV'. Right.
- 35-B-c-before-start.png: Task B (c): the box shown, the list scrolled to step 26 (its timer had already run): box at [44,193][532,292] / buttons y 308-396, list from y 424; step 26 box [22,504][110,592], text [121,504][427,628], 'Duration: 60 s, maximum.' [143,639][526,672], 'Time reached: 1:00.' [143,683][526,716], 'Run again' [143,727][296,815], note [143,958][548,1024]. ('Run again' is the start button of this step once its timer has run.)
- 36-B-c-after-start.png: Task B (c): 'Run again' touched: the box is gone at once; step 26 box [22,504][110,592] and text [121,504][427,628] at the SAME place; 'Duration' [143,639] same; 'Time reached: 1:00.' is replaced by the countdown '0:58 left' and a bar, so the button 'Stop' is at [143,766][249,854]: 39 px LOWER than 'Run again' [143,727][296,815] (the row's own timer display grew; the row did not move); the band above step 25 is gone (list from y 165, step 25 at [22,165]). Row right; the button moved 39 px inside the row (see the control without the box, 37).
- 37-B-c-ended-no-box.png: Task B (c): the timer of 36 ended by itself (60 s): 'Time reached: 1:00.', 'Run again' [143,727][296,815]; the box did NOT come back (a timer is a change of the checklist). CONTROL without the box: 'Run again' touched again: 'Stop' at [143,766][249,854], the same 39 px lower as in 36, so this shift is the timer display's own, not the box's. Right.
- 38-B-c-control-stopped.png: Task B (c): the control timer stopped with 'Stop' after 5 s: 'Duration: 60 s, maximum.', 'Held 0:05 of 60 s.', 'Run again', red 'Critical warning: The test was stopped before its duration.', the alert line, the note. Step 26 still 'Not answered'. No box. Right (the application's own reaction to my stop).
- 39-B-d-box-again.png: Task B (d): before, step 31 (no box) read '31. Perform positive check. Check that cells maintain above 1.00', 'Not answered', 'Duration: 3 min, minimum.', 'This is the default duration.', 'Start timer'. Home key, clock +7 h more (08:52 -> 15:52 UTC), back through the launcher: the box again, same sentence and buttons, same place [44,193][532,292]; the list shows step 28 from y 441. Right.
- 40-B-d-after-go.png: Task B (d): 'Go to the positive check' touched: the box is gone, the list shows at its top step 31: box [22,176][110,264], '31. Perform positive check. Check that cells maintain above 1.00' [121,176][427,333], 'Not answered', 'Duration: 3 min, minimum.' [143,344][526,377], 'This is the default duration.' [143,388][526,421], 'Start timer' [143,432][303,520] (ON the screen), 'The phone will alert at the end of a timer, ...' [143,531][526,630]; then steps 32 and 33. Nothing changed: '0 / 34', step 31 'Not answered', its timer not started ('Start timer' as before). Right.
- 41-B-e-no-box-after-go.png: Task B (e), first try: after 'Go' in 40, home key, clock +7 h more (15:53 -> 22:53 UTC), back through the launcher: NO box (the run came back at step 31 as left, dump e0); then scrolled to the top: no box, 'Diver:' at [22,187]. This is decision 4 of report B ('Once answered ("Not now" or "Go"), there is no new offer on this screen until the screen of the run is pushed again'); its step 5 of 'FOR THE DEVICE TESTER' reads 'Set the clock 7 hours later again and come back: the box returns' after 'Go' (they disagree; the device follows decision 4).
- 42-B-e-box-top.png: Task B (e): back key and 'Continue the checklist' (a new opening of the run screen): the box is back; scrolled to the top: box [44,193][532,292], buttons y 308-396, list from y 424, 'Diver:' [22,446][548,534], 'Dive Location:' 'Invented Reef Eight' [22,765][548,853]. Right.
- 43-B-e-typing-box-stays.png: Task B (e): the field 'Dive Location:' touched (FOC), 'X' typed with 'adb shell input text' (INVENTED): 'Invented Reef EightX'; the box STAYS; the field at the same place [22,765][548,853] (before and after); the navigation bar black (the field has the focus). Right.
- 44-B-e-before-tick.png: Task B (e): the focus still in 'Dive Location:' (scrolled out; navigation bar black), the list scrolled with the box shown: step 1 box [22,847][110,935], text [121,847][427,1004], 'Not answered'; 'Dive Buddy:', 'Today's Dive Number:' above. Box still shown.
- 45-B-e-after-tick.png: Task B (e): step 1's tick touched: the box is gone at once; step 1 box [22,847][110,935] and text [121,847][427,1004] at the SAME place, now ticked, 'Passed'; '1 / 34'; the rows above slid up into the place of the box (no band: 'Today's Dive Number:' at [22,484] in both). Right.
- 46-200-box.png: 200% (font_scale read back '2.0'), clock +7 h more (22:54 -> 05:54 UTC next day), home key before, back through the launcher: the box at the top, drawn y about 201-783: sentence [44,217][532,564] on six lines WHOLE (no scroll bar; the sentence node is not scrollable in the dump), 'Go to the positive check' [107,580][532,668], 'Not now' [374,679][532,767] on its own line; the list from y 795 to 1164: 369 px left under the box (the box takes about 60 % of the 974 px under the bar). The list came back showing 'Planned Depth:' at its top. Right (sentence whole, list still usable).
- 47-200-after-go.png: 200%: 'Go to the positive check': the box is gone; step 31 at the top of the list: box [22,201][110,289], '31. Perform positive check. Check that cells maintain above 1.00' [121,201][427,572] on five lines, 'Not answered', 'Duration: 3 min, minimum.' [143,583][526,699], 'This is the default duration.' [143,710][526,825], 'Start timer' [143,836][353,924]: ON the screen (whole, 240 px above the bottom of the list at 1164); 'The phone will alert at the end of a timer, ...' from y 935, cut by the bottom edge (needs a scroll). '1 / 34', nothing changed. Right.
- 48-200-noteB-R36.png: 200%, task A: the end of step 26: 'Duration: 60 s, maximum.' [143,213], 'Time reached: 1:00.', 'Run again' [143,408][341,496], the alert line on five lines [143,507][526,796], then the note '(Longer is not necessary and will damage the diaphragm.)' [143,829][548,1060] on four lines, starting at x 143 (the step text column is x 121); words wrap whole, nothing cut sideways; then step 27. The text of step 26 is just above (49). Right.
- 49-200-step26-top.png: 200%, task A: step 26 itself: box [22,238][110,326], '26. Perform negative check on air (should hold .18/.19)' [121,238][427,552] on four lines, 'Not answered', 'Duration: 60 s, maximum.' [143,563], 'Time reached: 1:00.', 'Run again' [143,758][341,846], the alert line; the note follows (48). At 200% the step and its note do not fit on one screen. Right.
- 50-200-about-top.png: 200%, task D: the About screen top: 'About'; 'Predive Checklist'; 'Checklist'; Draft notice on two lines; 'Version 1'; 'Made from these documents'; 'Protec Sidewinder Checklist (Adapted from Edd Sorenson)' on three lines / 'This document prints no revision.' on two; the KISS document starting at y 899, its revision line cut by the bottom edge (scrolls: 51). Right.
- 51-200-about-end.png: 200%, task D: the About screen scrolled to its end: 'Checklist', Draft notice, 'Version 1', 'Made from these documents', the PROTEC document with 'This document prints no revision.', 'Predive Checklist, ORCA SPIRIT ‐ SPIRIT LTE ‐ SPIRIT SIDEWINDER MANUAL' on three lines, 'Revision: MSL 72.161 Jetsam/Orca Spirit manual R.5' on two lines, whole [22,823][548,1098]; nothing cut sideways. Right.

## Point by point

### 4. A timer still alerts after the install over: right
- **In the background** (pictures 20 and 21):
  - Step 26 is the shortest timed step: "Duration: 60 s, maximum." The others are step 31 at the 3 min default and the pre-breathe step at 5 min, per sidewinder.json.
  - I touched "Start timer" at 01:33:42 UTC and pressed home at once.
  - The notification was posted:
    ```
    NotificationRecord(0x04eaa3fc: pkg=io.github.arnauddupuis.universalccrchecklist user=UserHandle{0} id=2000100026 tag=null importance=4 key=0|io.github.arnauddupuis.universalccrchecklist|2000100026|null|10120: Notification(channel=timer-end shortcut=null contentView=null vibrate=null sound=null defaults=0 flags=AUTO_CANCEL color=0x00000000 category=alarm vis=PRIVATE))
      uid=10120 userId=0
      opPkg=io.github.arnauddupuis.universalccrchecklist
      icon=Icon(typ=RESOURCE pkg=io.github.arnauddupuis.universalccrchecklist id=0x7f070067)
      flags=AUTO_CANCEL
    ...
            when=1796866483006/1796866483006
    ```
  - `android.title=String (End of a timer)`, `android.text=String (Step 26: 60 s reached.)`
  - The time is 01:34:43 UTC, 61 s after the start.
  - The channel: `NotificationChannel{mId='timer-end', mName=Timer alerts, ... mImportance=4, ... mAudioAttributes=AudioAttributes: usage=USAGE_ALARM ...}`
  - The shade (21) shows "CCR Checklist • now" with the bell, then "End of a timer" and "Step 26: 60 s reached.". The icon is a box with a tick.
- **With the screen asleep** (picture 23):
  - "Run again" at 01:35:20 UTC, then KEYCODE_SLEEP at once. `mWakefulness=Asleep` showed at 3 s and again at 70 s.
  - The notification was posted while asleep: the same record (`NotificationRecord(0x02cc4a0f … importance=4 … channel=timer-end … category=alarm`), `seen=false`, `when=1796866581005` (01:36:21 UTC, 61 s after the start).
  - After WAKEUP and `wm dismiss-keyguard`, the run shows "Time reached: 1:00." and "Run again", with the app's icon in the status bar.
- Logs: 4-notif-timer1.log and 4-notif-timer2-asleep.log.

### 5. Task D, the About screen: right
- **The home row (24).** Under "Checklists of the application" and "Sidewinder", with the Draft notice, the row reads "Predive Checklist / Checklist" with a chevron. The old package showed no chevron (02).
- **The About screen (25)**, every line:
  1. "About" (the bar, with Back)
  2. "Predive Checklist"
  3. "Checklist"
  4. "Draft, not validated: do not use it for a dive"
  5. "Version 1"
  6. "Made from these documents"
  7. "Protec Sidewinder Checklist (Adapted from Edd Sorenson)" / "This document prints no revision."
  8. "Predive Checklist, ORCA SPIRIT ‐ SPIRIT LTE ‐ SPIRIT SIDEWINDER MANUAL" / "Revision: MSL 72.161 Jetsam/Orca Spirit manual R.5"
- **The file** assets/checklists/sidewinder.json, lines 28–44 and 158–170:
  - `"key": "PROTEC"`, `"en": "Protec Sidewinder Checklist (Adapted from Edd Sorenson)"`, `"revision": "nonePrinted"`
  - `"key": "KISS"`, `"en": "Predive Checklist, ORCA SPIRIT ‐ SPIRIT LTE ‐ SPIRIT SIDEWINDER MANUAL"`, `"revision": {"en": "MSL 72.161 Jetsam/Orca Spirit manual R.5"}`
  - The list: `"title": {"en": "Predive Checklist"}`, `"kind": "checklist"`, `"version": 1`, `"madeFrom": ["PROTEC", "KISS"]`
  - Every line of the screen matches the file.
- **Gaps:** the title ends at y 171 and the kind starts at y 176 (5 px, about 4 dp). There are 38 px between the Draft notice and "Version 1".
- **The back key** returns to the home screen at the same place (26).
- **The version appears nowhere else I passed.** I searched the text of every uiautomator dump: the home screen, the unit (top to end), the whole run (23 pages, top to end), the cell form and Add a unit. "Version 1" is only in the About dump. The run has only "This version of the application …" notices.

### 6. Task A, the three notes: right, as the report describes
- The report of task A names R11 as "step 7". The screen numbers it **4** ("4. Turn on computer …"). Step 26 (R35) matches.
- **R36 under step 26, the negative check** (20; old place in 09/11):
  - Before: the note was at [55,597] (x 55, under the box column). The committed picture pictures-d16346a/23-e-timer-will-alert.png shows the same: the note at the left under the box column, wider than the step text.
  - Now: [143,959][548,1025], at x 143. The step text starts at x 121 (88 dp), so the note is one level in (104 dp), aligned with "Duration", the timer button and the alert line.
  - It now reads as part of step 26's block, on two lines, with nothing cut.
- **R50 under step 4, the readings in air** (27, with step 4 in 30):
  - "Range of the KISS manual in air: 9 to 13 mV" is at [143,779][548,845].
  - The text of step 4 is [121,609][427,766] when scrolled to it.
  - The note comes after the whole worksheet (three cells, the grey "/ .21" box, two blue boxes), so it is about one and a half screens below its step's text. It sits just above step 5.
- **R51 under step 30, the readings in oxygen** (28, with step 30 in 29):
  - "Good sensors should be in the range of 35‐ 60 mV at sea level in 100% oxygen." is at [143,709][548,808], on three lines.
  - Step 30's text is [121,672][427,928] when scrolled to it.
  - Again the note follows the whole worksheet and sits just above step 31.
- **Nothing is cut or squeezed** at 100% or at 200% (48, 49: R36 on four lines, words whole). At 200%, step 26 and its note do not fit on one screen.

### 7. Task B, the offer
How I set the clock:
- `settings put global auto_time 0`. Then `adb root` answered "adbd cannot run as root because the device is not rooted."
- `cmd alarm set-time <ms>` worked, exit 0:
  - 01:46:19 → 08:46:24 GMT
  - 08:52:39 → 15:52:39
  - 15:53:07 → 22:53:07
  - 22:54:46 → Fri 05:54:46
- Each time I pressed home before the change and came back through the launcher with the run shown.
- Logs: 7-clock-1.log to 7-clock-4.log.

- **No box before the change (31): right.** The last change was at 01:35 and the time was 01:46. The top of the run shows '0 / 34' and then 'Diver:' at y 187.
- **(a) The box (32): right.**
  - The sentence: "This checklist was last changed 6 h ago or more. The earlier ticks stay as they are. The positive check can be done again."
  - The buttons: "Go to the positive check" (tonal) and "Not now" (text).
  - Where: under "0 / 34", pinned above the list, drawn from about y 176 to 412, so about 24 % of the area under the bar. The list starts at y 424.
  - No Android dialog appeared.
- **(b) "Not now" (33, 34): right.**
  - The box goes. 'Diver:' stays at [22,446][548,534], Date at [22,556], Time at [22,655] and Location at [22,765]: the same bounds as before.
  - An empty band of about 280 px stays above 'Diver:', as the correction report says. Scrolling 150 px moves the fields up by 150.
  - The back key went to the home screen. "Continue the checklist" opened the run again at step 4, and the box was back (34).
- **(c) A timer with the box shown (35–38): the row is right. The button moved 39 px, and the same happens without the box.**
  - Before: step 26 box [22,504][110,592], text [121,504][427,628], "Run again" [143,727][296,815]. "Run again" is this step's start button once its timer has run.
  - I touched it. The box went at once. The row box and text stayed at the same bounds.
  - "Stop" appeared at [143,766][249,854], 39 px lower. The cause: "Time reached: 1:00." (33 px) is replaced by the countdown "0:58 left" and a bar.
  - The control without the box gave the same "Stop" bounds, [143,766][249,854]. So the shift belongs to the timer display, not to the box.
  - The timer ended by itself, and the box did not come back.
  - In the control I touched "Stop" after 5 s. The app then showed "Held 0:05 of 60 s." and red "Critical warning: The test was stopped before its duration." (38). I ran the timer once more to its end, which gave "Time reached: 1:00.".
- **(d) "Go to the positive check" (39, 40): right.**
  - After +7 h more the box came back (39).
  - After "Go", step 31 is at the top of the list:
    - row box [22,176][110,264]
    - text "31. Perform positive check. Check that cells maintain above 1.00" [121,176][427,333]
    - "Not answered"
    - "Duration: 3 min, minimum."
    - "This is the default duration."
    - "Start timer" [143,432][303,520], on the screen
    - the alert line
  - The row reads the same as before "Go", and '0 / 34' is unchanged.
- **(e) Typing with the box shown (41–45): right, but see the first try.**
  - First try (41): after the "Go" of (d), +7 h more and back through the launcher showed **no box**. This follows decision 4 of report B ("Once answered … there is no new offer on this screen until the screen of the run is pushed again"). It goes against its "FOR THE DEVICE TESTER" step 5 ("Set the clock 7 hours later again and come back: the box returns").
  - I pressed back and then "Continue the checklist", and the box was back (42).
  - I touched 'Dive Location:' (focused, [22,765][548,853]) and typed "X" with `adb shell input text`. The box stayed, and the field stayed at [22,765][548,853] (43).
  - I scrolled with the focus kept and touched step 1's tick at [22,847][110,935]. The box went at once. Step 1's box and text stayed at the same bounds, now 'Passed', and the counter read '1 / 34' (44, 45).

### 8. At 200%: right
- `font_scale` was read back as "2.0". I set the clock +7 h more and came back.
- **The box (46):** the sentence is whole on six lines and does not scroll inside the box. "Go to the positive check" fills one line and "Not now" is on its own line below. The box is drawn from about y 201 to 783, which is about 60 % of the area under the bar. 369 px of list are left under it.
- **"Go" (47):** step 31's row is at the top of the list (text on five lines, [121,201][427,572]). "Start timer" is **on the screen**, at [143,836][353,924]. Only the alert line below it is cut by the bottom edge.
- **About (50, 51):** scrolled to its end, the KISS revision is whole on two lines and nothing is cut.
- **A note (48, 49):** R36 is on four lines at x 143, with words whole.
- `font_scale` was set back to 1.0 and read back as "1.0".

### 9. The clock put back
- `settings put global auto_time 1` (read back as 1).
- `adb shell date` read "Fri Dec 11 05:59:16 GMT 2026" before. 15 s later it read "Thu Dec 10 01:59:34 GMT 2026", the same as the host UTC.

## WHAT STILL LOOKS WRONG, IN THE ORDER A DIVER WOULD MIND
1. **Notes R50 and R51 are far from their steps.** At 100% each note is about one and a half screens below its step's text, after the whole worksheet. It sits just above the next step (5 and 31), set in at x 143, the same column as a timer line. Their parent in the file is R11 and R42. A diver may read them as belonging to the step under them. This is how the task-A layout places a note after its step's content; I report it and do not judge it.
2. **The box comes back after "Not now" or "Go" only when the run screen is opened again** (back, then "Continue"). It does not come back on a return to the front. This follows decision 4 of report B, but contradicts that report's step 5 for the device tester. The main session should say which is wanted.
3. **"Not now" at the top of the run leaves an empty band of about 280 px** (28 % of the list) between "0 / 34" and 'Diver:' (33). This is by design. It does read as blank space until the diver scrolls.
4. **"Run again" to "Stop" moves the button 39 px down**, because the countdown is taller than "Time reached". This happens with and without the box. A second touch at the same place lands on the top edge of "Stop" (y 771 within 766–854).
5. **At 200%, the system back key twice did nothing on the run screen** after the return through the launcher. dumpsys showed `mCurrentFocus=null`. The back arrow in the bar worked, and after that the system back key worked again (from About). I cannot tell whether this comes from the cloud device or the app.

## What I could not do, and why
- This device draws no on-screen keyboard. Text was typed with `adb shell input text`, so the keyboard's "Done" and "Next" were not tried: the reviewer's worksheet "Done" scroll at 200% and the field band after "Done" were not checked.
- `adb root` is refused on this instance, so I set the clock with `cmd alarm set-time`.
- Sub-steps and the fourth cell cannot be seen with shipped content, and were not asked of me. TalkBack was not tried.
- I did not test "Not now" in the middle of the list.

## Instance stopped
- `gmsaas instances stop ea771481-88ea-4886-8f36-c17d1dd63085` exited 0, with no output.
- `gmsaas instances list` after the stop:
  ```
  UUID                                  NAME             ADB SERIAL    STATE
  ------------------------------------  ---------------  ------------  --------
  d2e32707-e1b8-4ed2-9606-9593fe0f6a9c  demo-android-16  0.0.0.0       RECYCLED
  ```
  trip-dt-package-8 is no longer listed. demo-android-16 is not ours and was not touched.

## Checkout at the end
- `git status --short` of /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d is empty.
- HEAD is still 560796d657d01da3a105ffeac26243f5329a592d.

## Scratch folder
/tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-8 (73M). It holds:
- the package copy and gen/
- the logs: 1-*, 2-*, 3-*, 4-*, 7-clock-*, 8-font-scale-*, 9-*
- 51 pictures and index.md
- instance.txt, the helper scripts and dumps/

## Questions for Arnaud
None.
