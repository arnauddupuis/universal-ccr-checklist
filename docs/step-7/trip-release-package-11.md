# Device test of the trip package 11 (commit 864f610: task G and round K11)

## Results to read first
- **Nothing holds the package.**
  - The permissions are the same as in package 10, with no `android.permission.INTERNET`.
  - The signer is the same.
  - Android accepted the install over the package he has: `adb install -r` answered "Performing Streamed Install / Success".
  - Everything was kept: the unit, its three cells, closed run A and its record, and run B in progress with "Invented Reef Eleven B", the readings 10.3/10.6/10.9 and "1 h 30 min" at step 14. POST_NOTIFICATIONS is still granted=true (USER_SET) and SCHEDULE_EXACT_ALARM is still allow.
- **The timer still alerts, in the background and with the screen asleep.**
  - Background: a notification was posted 60.3 s after the touch ("End of a timer / Step 26: 60 s reached.", importance=4, channel timer-end, category alarm, isNoisy=true).
  - Asleep: a new record was posted 60.3 s after the touch, while mWakefulness=Asleep.
- **The button of a timed step keeps its place.**
  - Through every change (start, stop, end, run again, "Keep going"), at 100% and 200%, in English and German, the button keeps the same left, top and bottom edges.
  - Its width follows its label: "Start timer" 160 px, "Run again" 153 px, "Stop" 106 px at 100%.
  - The lines that change are drawn under it. At the end of R37 and R46, "Run again" sits beside "Keep going" in English and under it in German at 200%. Both are whole.
- **The end, recorded on video (point 5 (b)):** "Stop / 0:01 left" changes directly to "Run again / Time reached: 1:00." at the same place. No frame shows a line or a "Saving" button at the place of the button, and the screen does not jump. The recorder took one frame about every 180 ms around the end, so a state shorter than that cannot be excluded.
- **The one-second wait works on the device, measured each time:**
  - **Double touch on "Stop"** (gap 69 ms): stopped, "Held 0:10 of 60 s.", no new run.
  - **Touch on "Stop" just after the end:**
    - at 60.17 s and at 60.52 s: "Time reached: 1:00.", no new run;
    - at 59.86 s: stopped, "Held 0:59 of 60 s.";
    - an extra control at 61.36 s, 1.36 s after the end: a new run started, as it should.
  - **Double touch on "Run again"** (59 ms), on "Start timer" (40 ms) and on "Keep going" (33 ms): the timer runs or keeps going.
- **Row 14** read "1 h 30 min" after the install over. I changed it to 2 and 5 ("…: 2 h 5 min"), and it was kept after a kill from the recents. The completed record shows "Value: 2 h 5 min".
- **Run B was completed.** The screen after the completion shows only "Checklist completed / Always perform a bubble check. / Always know your PO2! / Done".
  - First, a stopped negative check (step 26, "Held 0:08", a critical warning) made the final confirmation offer only "Aborted / Do not dive".
  - I ran step 26 again to its end, and then the completion was offered.
- The instance is stopped and verified. No file of the checkout changed.

## The checkout
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_b6d84c27-54c-1
- `GIT_OPTIONAL_LOCKS=0 git rev-parse HEAD`: 864f610b9286d3cd5c2337e9050938d44c9fb639, before and after.
- `git status --short`: empty before and empty at the end.
- Main checkout: I only read build/trip/universal-ccr-checklist-trip-2d47cce.apk. Its `git status --short` is empty.

## 1. Checklist files generated again (D70 (a))
- `python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen` exited 0. It wrote app-texts.json, cell-types.json and sidewinder.json.
- `cmp` against assets/checklists/: "same", exit 0, for all three. Logs: 1-generate.log and 1-cmp.log.

## 2. The build
- `/home/arnaud/Local_Installs/flutter/bin/flutter build apk --release` exited 0. Its last lines:
  ```
  Running Gradle task 'assembleRelease'...                           59.8s
  ✓ Built build/app/outputs/flutter-apk/app-release.apk (70.0MB)
  ```
- build/app/outputs/flutter-apk/app-release.apk: 70027267 bytes, sha256 `e966f2a510bde7ca735885939dbeacd660f4029aa674f4880909ee760c79ea57`.
- **The copy:** /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-11/universal-ccr-checklist-trip-864f610b9286d3cd5c2337e9050938d44c9fb639.apk. It is 70027267 bytes, sha256 `e966f2a510bde7ca735885939dbeacd660f4029aa674f4880909ee760c79ea57`.
- **`aapt2 dump badging`** (build-tools 36.0.0), exit 0:
  - `package: name='io.github.arnauddupuis.universalccrchecklist' versionCode='1' versionName='1.0.0'`
  - `minSdkVersion:'34'`, `targetSdkVersion:'36'`
  - `application-label:'CCR Checklist'`
- **`aapt2 dump permissions`**, exit 0. A `diff` against the log of package 10 is empty (exit 0), and `grep -c INTERNET` gives 0. **No difference, no INTERNET.**
  ```
  package: io.github.arnauddupuis.universalccrchecklist
  uses-permission: name='android.permission.RECEIVE_BOOT_COMPLETED'
  uses-permission: name='android.permission.SCHEDULE_EXACT_ALARM'
  uses-permission: name='android.permission.VIBRATE'
  uses-permission: name='android.permission.POST_NOTIFICATIONS'
  permission: io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION
  uses-permission: name='io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'
  ```
- **`apksigner verify --print-certs`**, exit 0:
  - `Signer #1 certificate DN: C=US, O=Android, CN=Android Debug`
  - `Signer #1 certificate SHA-256 digest: a95198205ad999f7f152e50013bcd07cbb1efb7cbac7ed6619cf1293dfdbd6c2`
  - This is the same digest as in trip-release-package-10.md.

## The device
- `gmsaas doctor` exited 0: "Authentication OK. Android SDK OK."
- The list before the start showed only `d2e32707-… demo-android-16 0.0.0.0 RECYCLED`. It is not ours and I did not touch it.
- `gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb trip-dt-package-11 --max-run-duration 150` exited 0 and gave `223ddabd-233e-4dff-9a3d-c9ec4a652126`. `instances get` showed it ONLINE.
- `adbconnect` exited 0 and gave localhost:37647. `adb devices` showed `localhost:37647 device`.
- The device: Android 16, 570x1230 px at 220 dpi, about 414 dp wide.
- I ran `wm dismiss-keyguard` and `svc power stayon true`.
- The instance id is in instance.txt in the scratch folder.

## 3. His package first, then the new one over it
- **His package:** /home/arnaud/Code/universal-ccr-checklist/build/trip/universal-ccr-checklist-trip-2d47cce.apk.
  - sha256 `26b0140a16e58a5cd5fdb5e4c0c067641b2018b5c320c57151cd80befdc8416a`, as expected.
  - `adb install -r` gave "Performing Streamed Install / Success".
- **What I did in it.** Every value is INVENTED:
  - Accepted the disclaimer.
  - Added the unit "Invented Package Eleven Unit" (Sidewinder, 3 cells).
  - Entered three galvanic cells with no manufacture date, installed 2026-11-19. I answered the unit's notifications notice "Not now".
- **Run A:**
  - Started from the unit with "Start Predive Checklist on Invented Package Eleven Unit" and chose Metric.
  - Typed the location "Invented Reef Eleven A".
  - Closed it from the menu with "Abort / Do not dive" and the reason "Invented reason for the test". The app said "The checklist is aborted and is kept in the past checklists."
- **Run B:**
  - Started the same way, with the location "Invented Reef Eleven B" and the air readings 10.3, 10.6 and 10.9.
  - At step 14, 1 in "h" and 30 in "min" gave "…: 1 h 30 min".
  - At step 26, "Allow notifications" opened Android's dialog, which I answered "ALLOW" (POST_NOTIFICATIONS granted=true, USER_SET).
  - `appops set … SCHEDULE_EXACT_ALARM allow`, read back as "SCHEDULE_EXACT_ALARM: allow".
  - Home key and back: step 26 read "The phone will alert at the end of a timer, also when it is locked or the application is in the background."
  - Left in progress with the home key.
- **Install over:** `adb install -r` of the new package gave:
  ```
  Performing Streamed Install
  Success
  ```
  - versionCode=1, firstInstallTime 10:02:01, lastUpdateTime 10:09:39.
  - `android.permission.POST_NOTIFICATIONS: granted=true, flags=[ USER_SET|USER_SENSITIVE_WHEN_GRANTED|USER_SENSITIVE_WHEN_DENIED]`
  - `SCHEDULE_EXACT_ALARM: allow`
- **Kept** (pictures 13 to 20):
  - The disclaimer came back, because "Do not show anymore" was never ticked. After "Accept", the app opened run B at step 14, "1 h 30 min" (fields 1 and 30).
  - The top of run B: location "Invented Reef Eleven B", Time 10:05.
  - Step 4: 10.3, 10.6 and 10.9.
  - Home: "Checklist in progress: Predive Checklist, Invented Package Eleven Unit, 2026-12-10".
  - The unit and its three cells: "Galvanic cell / Manufacture date not entered / Installed 2026-11-19".
  - The history: run B "In progress", run A "Aborted / Do not dive / No warning recorded".
  - The record of run A opens, with its reason, its location and its date.
  - **Right.**

## Index of the pictures (index.md, whole)
Folder: /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-11. Every value typed is INVENTED.

- 01-old-disclaimer.png: OLD package 2d47cce (his), fresh install, font_scale 1.0: 'Universal CCR Checklist', the disclaimer text, 'Do not show anymore' (not ticked), 'Accept'. Right.
- 02-add-unit.png: OLD package: 'Add a unit', 'Sidewinder' chosen, Draft notice, 'Name' 'Invented Package Eleven Unit' (INVENTED), '3 cells', 'Create the unit'. Right.
- 03-old-cell1-filled.png: OLD package: 'New cell', 'Unit: Invented Package Eleven Unit', 'Position 1', 'Galvanic cell' chosen, 'Manufacture date, optional' EMPTY, 'Installation date, optional' '2026-11-19' (INVENTED). Saved; cells 2 and 3 entered the same way. Right.
- 04-old-unit-three-cells.png: OLD package: the unit scrolled to its cells: 'Cell 1 · Galvanic cell', 'Manufacture date not entered', 'Installed 2026-11-19' (INVENTED), blue 'Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.', 'Change the cell'; same for cells 2 and 3; 'Correct the unit'. (The notifications notice of the unit was answered 'Not now'.) Right.
- 05-old-runA-top.png: OLD package: 'Start Predive Checklist on Invented Package Eleven Unit', 'Metric' chosen: run A, '0 / 34', 'Diver:', 'Date:' 2026-12-10, 'Time (HH:MM)' 10:04, 'Dive Location:' 'Invented Reef Eleven A' (INVENTED, focus), 'Planned Depth:' 'Value m' 'Optional', 'Planned Set Point:' 'Value bar' 'Optional', 'Today's Dive Number:'. Right.
- 06-old-runA-abort-dialog.png: OLD package, run A: menu 'Abort / Do not dive': dialog 'Abort this checklist?', 'It is recorded as "Aborted / Do not dive" and can no longer be changed.', 'Reason (optional)' 'Invented reason for the test' (INVENTED), 'Abort / Do not dive', 'Back to the checklist'. Right.
- 07-old-after-abort.png: OLD package: after 'Abort / Do not dive': back on the unit, the message 'The checklist is aborted and is kept in the past checklists.'; 'Start Predive Checklist', 'Past checklists', the cells. Run A is CLOSED. Right.
- 08-old-runB-readings.png: OLD package, run B (location 'Invented Reef Eleven B', INVENTED): step 4 'Not answered', Linearity Worksheet: Cell 1 '10.3 mV', Cell 2 '10.6 mV' (INVENTED, the fixtures of integration_test/outcomes_test.dart); Cell 3 '10.9' is below (in the dump x3), blue Info under each cell. Right.
- 09-old-runB-step14-1h30.png: OLD package, run B, step 14: '1' typed in 'h', '30' in 'min' (INVENTED): '14. Note surface interval before this dive: 1 h 30 min', 'Not answered (optional step)', 'Value', fields '1' h and '30' min (focus). Right.
- 10-old-runB-step26-not-allowed.png: OLD package, run B, step 26: '26. Perform negative check on air (should hold .18/.19)', 'Not answered', 'Duration: 60 s, maximum.', 'Start timer' at [143,577][303,665], grey note 'The phone will not sound, vibrate or alert at the end of a timer, also when it is locked or the application is in the background: notifications are not allowed.', 'Allow notifications', '(Longer is not necessary and will damage the diaphragm.)'. Right (notifications not yet allowed).
- 11-old-runB-step26-will-alert.png: OLD package, run B, after 'Allow notifications' at step 26 answered 'ALLOW' in Android's dialog (POST_NOTIFICATIONS granted=true, USER_SET), 'appops set ... SCHEDULE_EXACT_ALARM allow' (read back 'SCHEDULE_EXACT_ALARM: allow'), home key and back through the launcher: step 26 'Duration: 60 s, maximum.', 'Start timer', 'The phone will alert at the end of a timer, also when it is locked or the application is in the background.', '(Longer is not necessary and will damage the diaphragm.)'. Right.
- 12-old-history.png: OLD package: 'Past checklists': Draft notice; '2026-12-10 10:05 / Predive Checklist / In progress' (run B); '2026-12-10 10:04 / Predive Checklist / Aborted / Do not dive / No warning recorded' (run A). Right.
- 13-new-first-screen.png: NEW package 864f610 installed over (adb install -r: 'Success'), first start: the disclaimer again ('Do not show anymore' was never ticked), 'Accept'. Right.
- 14-new-after-accept.png: NEW package, after 'Accept': the application opens run B by itself where it was left, step 14 at the top: '14. Note surface interval before this dive: 1 h 30 min', 'Not answered (optional step)', fields '1' h and '30' min KEPT (INVENTED). Right.
- 15-new-runB-top.png: NEW package: top of run B kept: '0 / 34', 'Diver:' empty, 'Date:' 2026-12-10, 'Time (HH:MM)' 10:05, 'Dive Location:' 'Invented Reef Eleven B' (INVENTED), 'Planned Depth:' 'Value m' 'Optional', 'Planned Set Point:' 'Value bar' 'Optional', 'Today's Dive Number:'. Right.
- 16-new-runB-readings.png: NEW package: run B step 4 kept: Cell 1 '10.3 mV', Cell 2 '10.6 mV' (and Cell 3 '10.9' just below, read in the dump after a scroll) (INVENTED), the blue Info under each. Right.
- 17-new-home.png: NEW package: the home: 'Checklist in progress: Predive Checklist, Invented Package Eleven Unit, 2026-12-10', 'Continue the checklist', 'Your units', unit card 'Invented Package Eleven Unit', 'Sidewinder', 'Default unit', Draft notice, 'Cell 1 · Galvanic cell' and cells 2, 3 with the blue Info. Unit and cells KEPT. Right.
- 18-new-unit-cells.png: NEW package: the unit (top dump 'un': 'A checklist is in progress on this unit: Predive Checklist, 2026-12-10.', 'Continue the checklist') scrolled: 'Past checklists', 'Cells', 'Cell 1 · Galvanic cell / Manufacture date not entered / Installed 2026-11-19', Info, 'Change the cell', the same for cells 2 and 3. KEPT. Right.
- 19-new-history.png: NEW package: 'Past checklists' kept: '2026-12-10 10:05 / Predive Checklist / In progress' (run B) and '2026-12-10 10:04 / Predive Checklist / Aborted / Do not dive / No warning recorded' (run A). Same as picture 12. Right.
- 20-new-recA-top.png: NEW package: the record of run A (closed in the OLD package) opens: 'Aborted / Do not dive', 'Reason given for the abort: Invented reason for the test', 'Unit: Invented Package Eleven Unit', Draft notice, 'Diver: nothing entered', 'Date: 2026-12-10 10:04', 'Dive Location: Invented Reef Eleven A', the header values 'Value: nothing entered', 'Dive Buddy: nothing entered', step 1 'Not answered'. Right.
- 21-step26-before-start.png: NEW package, run B, step 26 before point 4: 'Duration: 60 s, maximum.', 'Start timer' at [143,691][303,779], 'The phone will alert at the end of a timer, also when it is locked or the application is in the background.', '(Longer is not necessary and will damage the diaphragm.)'. Right.
- 22-notif-shade.png: NEW package, point 4 (application in the background): 'Start timer' of step 26 touched at 10:12:50.697 (device clock), the home key at once; the shade at 10:14: 'CCR Checklist • now' with the bell ('Alerted'), 'End of a timer', 'Step 26: 60 s reached.'. dumpsys: importance=4, channel=timer-end, category=alarm, when=10:13:51.005 UTC (60.3 s after the touch), isNoisy=true. Right: the timer alerts.
- 23-step26-after-end-in-background.png: NEW package, back in the application after the end in the background: step 26 'Run again' (outlined) at [143,691][296,779] (the place of 'Start timer' [143,691][303,779]: same left, top, bottom; 7 px narrower, its own label), 'Time reached: 1:00.' under it, then the alert line. Right.
- 24-notif-shade-after-sleep.png: NEW package, point 4 with the screen ASLEEP: 'Run again' of step 26 touched at 10:14:38.71 and KEYCODE_SLEEP in the same shell call (10:14:38.79; mWakefulness=Asleep read 70 s later); dumpsys at 10:15:49: a new NotificationRecord (0x04eb1e5e) importance=4, channel=timer-end, category=alarm, when=10:15:39.003 UTC (60.3 s after the touch), isNoisy=true; then KEYCODE_WAKEUP, wm dismiss-keyguard, the shade: 'CCR Checklist • now', bell, 'End of a timer', 'Step 26: 60 s reached.'. Right: the timer alerts asleep too.
- 25-5a-before.png: Point 5 (a), 100%, English: step 26 before the touch: 'Run again' [143,691][296,779], 'Time reached: 1:00.' [143,790][526,823] under it. Right.
- 26-5a-running.png: 5 (a): 'Run again' touched at 10:16:19.74: 'Stop' [143,691][249,779] (same left, top, bottom; narrower, its label), '0:58 left' (large) [143,790][526,839] and the progress bar UNDER it, then the alert line. Right.
- 27-5a-ended-in-front.png: 5 (a): the timer ended with the application in front (10:17:19.8; picture at 10:17:23): 'Run again' [143,691][296,779], 'Time reached: 1:00.' under it; Android's heads-up 'End of a timer • now / Step 26: 60 s reached.' over the top of the screen. Right.
- 28-5a-run-again-running.png: 5 (a): 'Run again' touched at 10:17:29.70 (about 10 s after the end): 'Stop' [143,691][249,779], '0:58 left' under it. Right.
- 29-5a-stopped.png: 5 (a): 'Stop' touched at 10:17:36.99 (7.3 s after the start): 'Run again' [143,691][296,779], 'Held 0:07 of 60 s.' under it, then a red box 'Critical warning: The test was stopped before its duration.', then the alert line. Right (the button at the same place).
- 30-5b-end-frames-36-50.png: 5 (b): crops (y 640-1060) of frames 36 to 50 of 5b-end.mp4 (screenrecord started at device time 932.37 s, the timer started at 880.23 s, so its end at about 7.9 s of the video): frames 36-41 (6.81-7.62 s): 'Stop', '0:01 left', the full bar; frame 42 (7.80 s) and after: 'Run again' at the same place, 'Time reached: 1:00.' under it. No frame shows a line or a 'Saving' button at the place of the button; the button does not move. Right (the recorder took one frame every ~180 ms there: a state shorter than that would not be seen).
- 31-5b-end-full-frames-41-44.png: 5 (b): the whole frames 41 to 44 side by side: the screen does not jump: the title, step 25, step 26 and 'Duration' stay at the same height; the button stays; only what is under the button changes, and step 27 moves up by the height lost under the button ('0:01 left' and the bar replaced by the one line 'Time reached: 1:00.'). Right.
- 32-5c-before.png: Point 5 (c), the positive check = step 31 ('31. Perform positive check. Check that cells maintain above 1.00', 'Duration: 3 min, minimum.', 'This is the default duration.'): 'Start timer' [143,643][303,731], the alert line under it. Right.
- 33-5c-running.png: 5 (c): 'Start timer' touched at 10:20:26.99: 'Stop' [143,643][249,731], '2:58 left' and the bar under it. Right.
- 34-5c-ended.png: 5 (c): the end of step 31 in front (10:23:27; picture 10:23:28): 'Keep going' (filled) [143,643][307,731] at the place of 'Stop' (same left, top, bottom), 'Run again' (outlined) BESIDE it [318,643][471,731], 'Time reached: 3:00.' under them. Right.
- 35-5c-kept-going.png: 5 (c): 'Keep going' touched at 10:23:34.12 (about 7 s after the end): 'Stop' [143,643][249,731] at the same place, 'Keeping going: 3:09' (large; the dump 3 s later read 'Keeping going: 3:11') under it: the time goes on. Right.
- 36-5c-stopped-after-keep-going.png: 5 (c): 'Stop' touched at 10:23:40.35 (6.2 s after 'Keep going'): 'Run again' [143,643][296,731], 'Held 3:13 of 3 min.' under it (10:20:26.99 to 10:23:40.35 = 3 min 13.4 s), no warning box. Right.
- 37-6a-after-double-stop.png: 6 (a): step 26 started at 10:24:41.20, then at 10:24:51 TWO 'input tap' at the centre of 'Stop' (196,843) in ONE shell call: the two input commands ended at 10:24:51.379 and 10:24:51.448 (gap about 69 ms): 'Run again' [143,799][296,887], 'Held 0:10 of 60 s.', 'Critical warning: The test was stopped before its duration.'; 3 s later still 'Run again' and 'Held 0:10 of 60 s.': stopped, time held kept, NOT started again. Right.
- 38-6b-try1.png: 6 (b) try 1: 'Run again' touched (injected at about 316.25 s device clock), ONE touch at the centre of 'Stop' at about 376.42 s = 60.17 s after the start (0.17 s after the end): 'Run again', 'Time reached: 1:00.' (the end recorded), NO new run (still so 2 s later); Android's heads-up 'End of a timer' at the top. Right.
- 39-6b-try2.png: 6 (b) try 2: touch at 60.52 s after the start (0.52 s after the end): 'Run again', 'Time reached: 1:00.', NO new run (still so 2 s later). Right.
- 40-6b-try3.png: 6 (b) try 3: touch at 59.86 s after the start (before the end): 'Run again', 'Held 0:59 of 60 s.', 'Critical warning: The test was stopped before its duration.': the timer was stopped by the touch. Right.
- 41-6b-try4-control.png: 6 (b) control try 4 (added): touch at 61.36 s after the start (1.36 s after the end): a NEW run started: 'Stop' [143,799][249,887], '0:59 left'. Right (more than one second after the end).
- 42-6c-after-double-start.png: 6 (c): after a stop ('Held 0:28 of 60 s.'), TWO 'input tap' on 'Run again' (219,843) in one shell call (ended 10:30:32.576 and 10:30:32.635, gap about 59 ms): 'Stop' [143,799][249,887], '0:59 left'; 3 s later 'Stop', '0:51 left': the timer runs, it was NOT stopped by the second touch. Right.
- 43-34-before.png: 5 (c) last timed step = step 34 ('34. Pre-breathe the KISS rebreather for at least 5 minutes before entering the water', 'As printed: for at least 5 minutes', 'Duration: 5 min, minimum.'): 'Start timer' [143,839][303,927]. Right.
- 44-34-after-double-start.png: 6 (c) with 'Start timer': TWO 'input tap' on 'Start timer' of step 34 (223,883) in one shell call (ended 10:31:48.315 and 10:31:48.354, gap about 40 ms): 'Stop' [143,839][249,927], '4:59 left' and the bar: the timer runs, NOT stopped. Right.
- 45-34-ended.png: 5 (c) step 34 ended in front (10:36:48; picture 10:36:51): 'Keep going' (filled) [143,839][307,927] at the place of 'Stop', 'Run again' (outlined) BESIDE it [318,839][471,927], 'Time reached: 5:00.'; Android's heads-up 'End of a timer / Step 34: 5 min reached.'. Right.
- 46-34-after-double-keep-going.png: 6 (added, the reviewer's list): TWO 'input tap' on 'Keep going' of step 34 (225,883) in one shell call, 7 s after the end (ended 10:36:59.002 and 10:36:59.035, gap about 33 ms): 'Stop' [143,839][249,927], 'Keeping going: 5:12' (dump 'Keeping going: 5:14'): it keeps going, the second touch did not stop it. Right.
- 47-34-stopped.png: 5 (c) step 34: 'Stop' touched at 10:37:04.64 (5.6 s after 'Keep going'): 'Run again' [143,839][296,927], 'Held 5:16 of 5 min.' (10:31:48.30 to 10:37:04.64 = 5 min 16.3 s). Right.
- 48-7-200-26-before.png: Point 7, 200% (font_scale read back '2.0'), English: step 26 before the start: 'Duration: 60 s, maximum.' (two lines), 'Run again' [143,440][341,528] whole, 'Held 0:19 of 60 s.' (the stop of point 6), the Critical warning box. Right.
- 49-7-200-26-running.png: 7, 200%: 'Run again' touched at 10:43:10.21: 'Stop' [143,440][255,528] (same left, top, bottom), '0:58 left' and the bar under it. Whole. Right.
- 50-7-200-26-stopped.png: 7, 200%: 'Stop' touched at 10:43:18.65: 'Run again' [143,440][341,528], 'Held 0:08 of 60 s.', the Critical warning box. Whole. Right.
- 51-7-200-31-before.png: 7, 200%, English: step 31 before the start: 'Duration: 3 min, minimum.', 'This is the default duration.', 'Run again' [143,523][341,611] whole, 'Held 3:13 of 3 min.'. Right.
- 52-7-200-31-running.png: 7, 200%: 'Run again' touched at 10:44:41.25: 'Stop' [143,523][255,611] (same left, top, bottom), '2:58 left' and the bar under it. Right.
- 53-7-200-31-stopped.png: 7, 200%: 'Stop' touched at 10:44:48.46: 'Run again' [143,523][341,611], 'Held 0:07 of 3 min.', the Critical warning box. Right.
- 54-7-settings-deutsch.png: 7: the settings of the application at 200%, 'Sprache': 'Deutsch' chosen (the screen is now German: 'Einstellungen'; 'Diese Übersetzung wurde nicht von einem menschlichen Taucher ...'). Right.
- 55-7-de-31-before.png: 7, 200%, GERMAN: step 31 before the start: 'Nicht beantwortet', 'Dauer: 3 min, Minimum.', 'Dies ist die Standarddauer.', 'Erneut starten' [143,738][409,826] whole, '0:07 von 3 min gehalten.', 'Kritische Warnung: Der Test wurde vor Ablauf seiner Dauer beendet.' Right.
- 56-7-de-31-running.png: 7, 200%, German: 'Erneut starten' touched at 10:47:48.70: 'Stoppen' [143,738][314,826] (same left, top, bottom), 'Noch 2:58' and the bar under it, 'Das Telefon wird am Ende eines Timers alarmieren, auch wenn es gesperrt ist ...'. Whole. Right.
- 57-7-de-31-ended.png: 7, 200%, German: the end of step 31 in front (10:50:48.7; picture 10:50:57): 'Weiterlaufen lassen' (filled) [143,738][499,826] at the place of 'Stoppen', 'Erneut starten' (outlined) UNDER it [143,837][409,925], both whole; 'Zeit erreicht: 3:00.' under them. Right.
- 58-7-de-31-kept-going.png: 7, 200%, German: 'Weiterlaufen lassen' touched at 10:51:04.74 (16 s after the end): 'Stoppen' [143,738][314,826] at the same place, 'Läuft weiter: 3:18' (two lines) under it. Right.
- 59-7-de-31-stopped.png: 7, 200%, German: 'Stoppen' touched at 10:51:10.91 (6.2 s later): 'Erneut starten' [143,738][409,826], '3:22 von 3 min gehalten.' (10:47:48.70 to 10:51:10.91 = 3 min 22.2 s), no warning box. Right.
- 60-7-back-english-100.png: 7: back to 'Same as the phone (English)' (the setting before the test) and font_scale 1.0 (read back '1.0'): 'Settings', 'Language'. Right.
- 61-8-step14-still-1h30.png: Point 8: step 14 after all of the above in the NEW package: '14. Note surface interval before this dive: 1 h 30 min', 'Not answered (optional step)', fields '1' h and '30' min (the values typed in the OLD package). Right.
- 62-8-step14-2h5.png: 8: hours cleared (MOVE_END, two DEL) and '2' typed, minutes cleared and '5' typed, focus removed (menu opened, back key): '14. Note surface interval before this dive: 2 h 5 min', fields '2' h and '5' min. Right.
- 63-8-recents.png: 8: the recents screen with the run at step 14 '2 h 5 min'; the card was then swiped up: 'pidof' then gave no process (the application was killed). Right.
- 64-8-after-kill.png: 8: the application opened again from the launcher (the disclaimer, 'Accept'): it opens run B at step 14: '14. Note surface interval before this dive: 2 h 5 min', fields '2' h and '5' min KEPT. Right.
- 65-8-final-confirmation-top.png: 8: run B after a touch on every box but 7, 9, 14 (31 / 34) and the invented values (below): 'Final confirmation', 'Predive Checklist', 'Unit: Invented Package Eleven Unit', red 'Critical warning: This checklist has a critical warning.', 'Warnings that will be recorded': step 4 with the three 'Info: Its manufacture date is missing...', 'Step 26: ...' with 'Critical warning: The test was stopped before its duration.' (the stop of point 7). Right (the stopped negative check is a critical warning).
- 66-8-final-confirmation-end.png: 8: the end of that confirmation: 'Failed steps' 'None.', 'Skipped steps' 'Step 7', 'Step 9', 'Step 14: Note surface interval before this dive: 2 h 5 min', 'Once completed, it can no longer be changed.', and ONLY 'Aborted / Do not dive': with the critical warning of step 26 the completion is not offered. So step 26 was run again to its end before the completion (below).
- 67-8-final-ready-end.png: 8: step 26 run again at 11:02:21.6 and left to its end ('Time reached: 1:00.'), then the final confirmation again: no critical warning any more; warnings: the three 'Info: Its manufacture date is missing...'; 'Failed steps' 'None.'; skipped 'Step 7', 'Step 9', 'Step 14: Note surface interval before this dive: 2 h 5 min' (the line breaks between '2 h' and '5 min'); 'Once completed, it can no longer be changed.'; the big button 'Are you certain that you correctly checked everything (need I remind you that your life depends on it)?'; 'Aborted / Do not dive'. Right.
- 68-8-after-completion.png: 8: the screen after the completion of run B, whole (the dump has only these nodes): title 'Checklist completed', 'Always perform a bubble check.', 'Always know your PO2!', 'Done'. Nothing else, no line between them. Right.
- 69-8-history-after-completion.png: 8: after 'Done' (the unit with 'Start Predive Checklist on Invented Package Eleven Unit'), 'Past checklists': '2026-12-10 10:05 / Predive Checklist / Completed / 3 warnings recorded' (run B) and '2026-12-10 10:04 / Predive Checklist / Aborted / Do not dive / No warning recorded' (run A). Right.
- 70-8-recB-top.png: 8: the record of run B, top: 'Completed' (tick icon), 'Unit: Invented Package Eleven Unit', Draft notice, 'Diver: nothing entered', 'Date: 2026-12-10 10:05', 'Dive Location: Invented Reef Eleven B', the header values 'Value: nothing entered', 'Dive Buddy: nothing entered', steps 1 and 2 'Passed'. Right.
- 71-8-recB-step14.png: 8: the record of run B at step 14: circle-minus icon, '14. Note surface interval before this dive: 2 h 5 min', 'Skipped / not applicable (optional step)', 'Value: 2 h 5 min' (accessibility text 'Value: 2 hours 5 minutes'); no field to type (no EditText in the dump). Steps 11-13 'Passed', 15 'Passed (optional step)' 'Value: nothing entered', 16 '6.5 kg'. Right.
- 72-8-recB-step26.png: 8: the record of run B at step 26 (a timed step): ticked, 'Passed', 'Duration: 60 s, maximum.', 'Held 1:00 of 60 s.' (the run of 11:02 that reached its end; the live screen said 'Time reached: 1:00.'), '(Longer is not necessary and will damage the diaphragm.)'; no button. Steps 27, 28 ('Value: 207 bar'). Right.
- 73-8-recB-end.png: 8: the end of the record of run B: step 33 'Passed', step 34 'Passed (optional step)', 'As printed: for at least 5 minutes', 'Duration: 5 min, minimum.', 'Held 5:16 of 5 min.', reminders 35 and 36, 'The diluent tank is NOT an adequate gas supply for emergency situations.', 'Free notes: nothing entered'. Right.

## 4. A timer still alerts
This was the first look, before any change of the clock.

- **In the background:** I touched "Start timer" of step 26 at 10:12:50.697 (device clock) and pressed the home key in the same shell call.
  - At 10:14 the shade showed "CCR Checklist • now", the bell, "End of a timer", "Step 26: 60 s reached." (picture 22).
  - `dumpsys notification --noredact | grep -A 12 io.github.arnauddupuis.universalccrchecklist`, abridged:
    ```
    NotificationRecord(0x04982ce9: pkg=io.github.arnauddupuis.universalccrchecklist user=UserHandle{0} id=2000100026 tag=null importance=4 key=0|io.github.arnauddupuis.universalccrchecklist|2000100026|null|10120: Notification(channel=timer-end shortcut=null contentView=null vibrate=null sound=null defaults=0 flags=AUTO_CANCEL color=0x00000000 category=alarm vis=PRIVATE))
      flags=AUTO_CANCEL
      when=1796897631005/1796897631005
      stats=SingleNotificationStats{... requestedImportance=4, naturalImportance=4, isNoisy=true}
      NotificationChannel{mId='timer-end', mName=Timer alerts, ..., mImportance=4, ..., mAudioAttributes=AudioAttributes: usage=USAGE_ALARM ...}
    ```
  - `when` is 10:13:51.005 UTC, 60.3 s after the touch. **Right.**
- **Asleep:** I touched "Run again" at 10:14:38.71 and sent KEYCODE_SLEEP in the same call (10:14:38.79).
  - 70 s later `mWakefulness=Asleep`.
  - dumpsys showed a new `NotificationRecord(0x04eb1e5e … importance=4 … channel=timer-end … category=alarm …)` with `when=1796897739003` (10:15:39.003 UTC, 60.3 s after the touch) and isNoisy=true.
  - Then KEYCODE_WAKEUP and `wm dismiss-keyguard`. The shade showed the same notification (picture 24). **Right.**

## 5. The button of a timed step keeps its place (100%, English)
- **(a) Step 26** (pictures 21 and 23 to 29). Positions are `[left,top][right,bottom]` in screen pixels.
  - Before: "Start timer" `[143,691][303,779]`; after point 4, "Run again" `[143,691][296,779]` with "Time reached: 1:00." under it.
  - Touch: "Stop" `[143,691][249,779]`, with "0:58 left" and the bar under it.
  - Ended in front: "Run again" `[143,691][296,779]`, "Time reached: 1:00.".
  - Touch "Run again": "Stop" `[143,691][249,779]`.
  - Touch "Stop" 7.3 s later: "Run again" `[143,691][296,779]`, **"Held 0:07 of 60 s."**, and a red box "Critical warning: The test was stopped before its duration.".
  - The left, top and bottom edges are the same in every state. Only the width follows the label. **Right.**
- **(b) The instant of the end** (pictures 30 and 31; video 5b-end.mp4; ffmpeg is on this machine).
  - The timer started at device time 880.23 s. `screenrecord --time-limit 12` started at 932.37 s, and the end falls at about 7.9 s of the video.
  - Frames 36 to 41 (6.81 to 7.62 s) show "Stop", "0:01 left" and the full bar. Frame 42 (7.80 s) and after show "Run again" at the same place and "Time reached: 1:00." under it.
  - No frame shows the line of the end at the place of the button, and the screen does not jump: the title, step 25 and "Duration" stay at the same height. Only the content under the button gets shorter, and step 27 moves up.
  - Limit: the recorder took one frame about every 180 ms around the end. **Right.**
- **(c) The positive check, step 31 (3 min)** (pictures 32 to 36):
  - "Start timer" `[143,643][303,731]`, then "Stop" `[143,643][249,731]`.
  - At the end: **"Keep going" `[143,643][307,731]` at the place of "Stop", "Run again" beside it at `[318,643][471,731]`**, and "Time reached: 3:00.".
  - "Keep going", touched 7 s after the end: "Stop" `[143,643][249,731]`, "Keeping going: 3:09".
  - "Stop", 6.2 s later: "Run again", **"Held 3:13 of 3 min."** (the measured time is 3 min 13.4 s). **Right.**
- **(c) The last timed step, step 34 (5 min)** (pictures 43 to 47):
  - "Start timer" `[143,839][303,927]`.
  - At the end: "Keep going" `[143,839][307,927]`, "Run again" `[318,839][471,927]`, "Time reached: 5:00.".
  - After "Keep going": "Stop" `[143,839][249,927]`, "Keeping going: 5:12".
  - After "Stop": **"Held 5:16 of 5 min."** (measured 5 min 16.3 s). **Right.**

## 6. A second touch and a late touch
All touches are `input tap` inside one `adb shell` call. The times are from the device clock.

- **(a) Double touch on "Stop"** of step 26, 10 s into the run. The two input commands ended at 10:24:51.379 and 10:24:51.448, **a gap of about 69 ms**.
  - Result: "Run again", **"Held 0:10 of 60 s."**, and the critical warning box. 3 s later it was the same: **no new run** (picture 37). **Right.**
- **(b) One touch at the centre of the button (196,843) near the end:**

  | Try | Touch after the start | Result | Verdict |
  |---|---|---|---|
  | 1 | **60.17 s** (0.17 s after the end) | "Run again", "Time reached: 1:00.", no new run, also 2 s later (picture 38) | Right |
  | 2 | **60.52 s** | the same, no new run (picture 39) | Right |
  | 3 | **59.86 s** (before the end) | stopped by the touch, **"Held 0:59 of 60 s."** with the critical warning (picture 40) | Right |
  | 4 (extra control) | **61.36 s** (1.36 s after the end) | a new run started: "Stop", "0:59 left" (picture 41) | Right, over one second |

- **(c) "Run again" then a second touch at once** (gap about 59 ms): the timer runs ("0:59 left", then "0:51 left" 3 s later). It was not stopped (picture 42).
  - The same on **"Start timer"** of step 34 (gap about 40 ms): it runs (picture 44). **Right.**
- **Extra, from the reviewer's list: double touch on "Keep going"** of step 34 (gap about 33 ms): "Stop", "Keeping going: 5:12". It keeps going (picture 46). **Right.**

## 7. At 200%, then German at 200%
- `settings put system font_scale 2.0`, read back as "2.0".
- **Step 26** (pictures 48 to 50):
  - "Run again" `[143,440][341,528]`, then "Stop" `[143,440][255,528]` with "0:58 left", then "Run again" `[143,440][341,528]` with "Held 0:08 of 60 s.".
  - Whole, at the same place. **Right.**
- **Step 31** (pictures 51 to 53): "Run again" `[143,523][341,611]`, then "Stop" `[143,523][255,611]`, then "Run again" with "Held 0:07 of 3 min.". **Right.**
- **German** ("Deutsch" in the app's Settings, picture 54), step 31 (pictures 55 to 59):
  - "Erneut starten" `[143,738][409,826]`, then "Stoppen" `[143,738][314,826]` with "Noch 2:58".
  - **At the end: "Weiterlaufen lassen" `[143,738][499,826]` at the place of "Stoppen", and "Erneut starten" `[143,837][409,925]` under it.** Both are whole, with "Zeit erreicht: 3:00.".
  - "Weiterlaufen lassen": "Stoppen" `[143,738][314,826]`, "Läuft weiter: 3:18".
  - "Stoppen": "Erneut starten" `[143,738][409,826]`, **"3:22 von 3 min gehalten."** (measured 3 min 22.2 s). **Right.**
- I set it back to "Same as the phone (English)", the setting before the test, and font_scale back to 1.0, read back "1.0" (picture 60).

## 8. Row 14 and the completion of run B
- **Step 14 still read "1 h 30 min"** with fields 1 and 30 (picture 61).
- I cleared both fields (MOVE_END and two DEL) and typed 2 and 5. The sentence read **"14. Note surface interval before this dive: 2 h 5 min"** (picture 62).
- I swiped the app away in the recents (`pidof` then found no process) and opened it again (disclaimer, "Accept"). It reopened run B at step 14, still "2 h 5 min" with 2 and 5 (pictures 63 and 64). **Right.**
- **How I completed run B** (every value is INVENTED):
  - I touched every box except 7, 9 and 14 (31/34): steps 7 and 9 because they would ask for a value I have no fixture for, step 14 so it is recorded as skipped with its value, as in package 10.
  - I typed the fixtures of integration_test/outcomes_test.dart:
    - step 5: 98.7;
    - step 6: "Invented diluent 19/41";
    - step 16: 6.5;
    - step 28: 207;
    - step 29: 193;
    - step 30 Actual: 47.2, 48.4 and 49.6. A mis-tap first put "47.248.4" in cell 1; I cleared it and typed 47.2 again.
  - The first final confirmation showed **"Critical warning: This checklist has a critical warning."** for step 26, "The test was stopped before its duration.", left by the 200% stop. Its only button was **"Aborted / Do not dive"** (pictures 65 and 66).
  - I ran step 26 again to its end ("Time reached: 1:00."). Then the confirmation listed the three Info warnings, "Failed steps: None." and the skipped steps 7, 9 and "Step 14: … 2 h 5 min", with the big button (picture 67).
- **After the completion** (picture 68), the whole screen is: "Checklist completed", "Always perform a bubble check.", "Always know your PO2!", "Done". Nothing else, no line between them. **Right.**
- **History** (picture 69): run B "Completed / 3 warnings recorded", run A "Aborted / Do not dive / No warning recorded". **Right.**
- **The record of run B:**
  - Top (picture 70): "Completed", the unit, the location and the date.
  - Step 14 (picture 71): "Skipped / not applicable (optional step)", "Value: 2 h 5 min"; its accessibility text is "Value: 2 hours 5 minutes". No field can be typed.
  - Step 26 (picture 72): "Passed", "Held 1:00 of 60 s.".
  - End (picture 73): step 34 "Held 5:16 of 5 min.", the reminders, "Free notes: nothing entered".
  - **Right.**

## WHAT STILL LOOKS WRONG, IN THE ORDER A DIVER WOULD MIND
1. **A stopped negative check blocks the completion.** Step 26 says "Duration: 60 s, maximum.", but stopping it before 60 s records "Critical warning: The test was stopped before its duration.". The final confirmation then offers only "Aborted / Do not dive" until the timer is run to its end. This is not new to this round, and I state nothing about whether the rule is right. A diver who stops the test early on purpose will meet it.
2. **The narrow "Stop" sits inside the wider "Run again" and "Keep going".** The centre of "Stop" (196 px) falls inside "Run again" (143 to 296 px). A late touch lands on the new button, and only the one-second wait protects it. That wait worked in every try. The 0.17 s and 0.52 s tries were refused, and 1.36 s started a new run.
3. **Different words for the same thing.** At the end, the live screen says "Time reached: 1:00." and the record says "Held 1:00 of 60 s.". This is minor wording.
4. **Line breaks inside a duration.** The final confirmation breaks "…this dive: 2 h" / "5 min". This is a minor point of reading.
5. **Android's heads-up covers the top of the run** for a few seconds at the end of a timer in front (pictures 27, 38 and 45). This is Android, not the app.
6. Every package still has versionCode 1 (D92 (c), known).

## What I could not do, and why
- **The keyboard:** this cloud device draws no on-screen keyboard. I typed with `adb shell input text` and removed the focus with the menu and the back key.
- **TalkBack** was not run, so a double tap inside the second with a screen reader was not tried.
- **The ripple or touch sound of a refused touch:** I hear no sound on this device, and the screenshots fall seconds after the touch, so no ripple was captured.
- **The one-second wait after coming back to the front** after an end in the background, and the "first touch works at once" after opening the run again, were not timed. After the end in the background, my first touch on "Run again" a few seconds later worked.
- **The video of the end** has about 180 ms between frames around the end, so a shorter in-between state cannot be excluded.
- **The room of "Reset"** cannot be seen on a device: no shipped list is a reminder list.
- The "2 seconds after a change" was always met, and often exceeded (5 to 16 s), because each screenshot and dump takes about 4 s.

## The instance
- `gmsaas instances stop 223ddabd-233e-4dff-9a3d-c9ec4a652126` exited 0.
- `gmsaas instances list` after the stop:
  ```
  UUID                                  NAME             ADB SERIAL    STATE
  ------------------------------------  ---------------  ------------  --------
  d2e32707-e1b8-4ed2-9606-9593fe0f6a9c  demo-android-16  0.0.0.0       RECYCLED
  ```
- trip-dt-package-11 is no longer listed. demo-android-16 is not ours and I did not touch it.
- font_scale was 1.0 and the language "Same as the phone (English)" before the stop.

## Checkout at the end
- `GIT_OPTIONAL_LOCKS=0 git status --short` in the worktree: empty. HEAD is still 864f610b9286d3cd5c2337e9050938d44c9fb639.
- The main checkout's `git status --short` is empty.
- The build wrote only git-ignored paths: build/ (with build/app/outputs/flutter-apk/app-release.apk), .dart_tool/ and the ignored android/ files.

## Files
Everything is in /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-11 (about 93 MB):
- the package copy;
- index.md and the 73 pictures;
- 5b-end.mp4 and 5b-frames/;
- one log per command: 1-*, 2-*, 3-*, 4-*, 4b-*, 5a-*, 5b-*, 5c-*, 6*-*, 7-*, 8-ticks.log, 9-stop.log and 9-list-after.log;
- instance.txt;
- dumps/ and gen/;
- my helper scripts, adapted from dt-trip-package-10.

## Questions for Arnaud
none
