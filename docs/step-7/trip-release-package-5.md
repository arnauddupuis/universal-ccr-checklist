# Device test of the K7 package (commit 8f15eed): build, install and pictures

**Result:** The timer notification IS posted, and its small icon is the box with a tick. That is true with the application in the background and with the screen locked. The new drawable `ic_notification` is in the release package and Android uses it. Every point of D78 that I checked on the device is right. Nothing a diver would mind is wrong; three small observations are listed below. The instance is stopped and verified.

**Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_8e06e334-74b-1
- `git rev-parse --short HEAD` gave 8f15eed (full 8f15eed58e1327cbc2b8cfc6d4c4261ea2691a4f).
- `git status --short` was empty before the work, empty after the build and empty at the end.

**Scratch folder:** /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-5 (pictures, logs, dumps/, gen/, helpers copied from dt-trip-package-4, newunit.sh, index.md, instance.txt). Every name, date and value I typed is INVENTED.

## 1. The checklist files before the build (D70 (a))
- `python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen`: exit 0. It wrote app-texts.json, cell-types.json and sidewinder.json.
- `cmp` with assets/checklists/: `app-texts.json exit=0`, `cell-types.json exit=0`, `sidewinder.json exit=0`. No file exists on one side only.
- Logs: 1-generate.log, 1-cmp.log.

## 2. The build
- `flutter build apk --release`: **exit 0**. Last line: `✓ Built build/app/outputs/flutter-apk/app-release.apk (69.5MB)`. Log: 2-build-release.log.
- Size: 69,502,979 bytes.
- sha256: **8871b690419c22a75fa4b86f70708a214f82f51d1b0f3cf2024c01645d99394c**
- `aapt2 dump badging` (build-tools 36.0.0), exit 0:
  - `package: name='io.github.arnauddupuis.universalccrchecklist' versionCode='1' versionName='1.0.0'`
  - `minSdkVersion:'34'`, `targetSdkVersion:'36'`
  - `application-label:'CCR Checklist'`
  - `application: label='CCR Checklist' icon='res/BW.xml'`
- `aapt2 dump resources`:
  - `resource 0x7f070067 drawable/ic_notification () (file) res/vO.xml type=XML`
  - `mipmap/ic_launcher` is present.
- `aapt2 dump permissions`, exit 0. **There is no difference from the list of docs/step-7/trip-release-package-4.md**: a `diff` with the package-4 log is empty. **There is no android.permission.INTERNET** (`grep -c INTERNET` gives 0).
  ```
  package: io.github.arnauddupuis.universalccrchecklist
  uses-permission: name='android.permission.RECEIVE_BOOT_COMPLETED'
  uses-permission: name='android.permission.SCHEDULE_EXACT_ALARM'
  uses-permission: name='android.permission.VIBRATE'
  uses-permission: name='android.permission.POST_NOTIFICATIONS'
  permission: io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION
  uses-permission: name='io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'
  ```
- `apksigner verify --print-certs`, exit 0 (Java native-access warnings left out). The digest is the same as in trip-release-package-4.md:
  ```
  Signer #1 certificate DN: C=US, O=Android, CN=Android Debug
  Signer #1 certificate SHA-256 digest: a95198205ad999f7f152e50013bcd07cbb1efb7cbac7ed6619cf1293dfdbd6c2
  ```
- **The copy:** /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-5/universal-ccr-checklist-trip-8f15eed.apk
  - 69,502,979 bytes
  - sha256 8871b690419c22a75fa4b86f70708a214f82f51d1b0f3cf2024c01645d99394c (the same as the build)
- Untracked output: only `build/` of the checkout, which git ignores (`git status --short` is empty).

## The device
- **Prerequisites:**
  - `gmsaas doctor`: exit 0, "Authentication OK. Android SDK OK."
  - `gmsaas instances list` before the start: only `d2e32707-… demo-android-16 RECYCLED`. It is not ours and I did not touch it.
- **Start:** `gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb trip-dt-package-5 --max-run-duration 120` gave exit 0 and UUID **25789f61-8cbc-4c85-8513-3bc67ccda913**.
  - `gmsaas instances get`: ONLINE.
  - `adbconnect`: localhost:35211. `adb devices`: `localhost:35211 device`.
- **The device:** Android 16, 570x1230 at 220 dpi (about 414 dp wide).
  - I ran `wm dismiss-keyguard` and `svc power stayon true`.
  - `adb install`: Success.
- **A new installation:** `dumpsys package` shows `android.permission.POST_NOTIFICATIONS: granted=false, flags=[ USER_SENSITIVE_WHEN_GRANTED|USER_SENSITIVE_WHEN_DENIED]`.

## 3. The points at the normal text size (font_scale 1.0)
- **Start, disclaimer, home (01, 02):** the disclaimer, then the home screen with "No unit yet.". **No dialog of Android.** Right.
- **The unit:** "Invented Package Five Unit" (INVENTED), Sidewinder, three galvanic cells, each installed 2026-11-11 (INVENTED), no manufacture date (03–07).
  - Before any cell there is no notice (04). That is right: nothing waits.
- **(a) THE NOTICE (06, 08):** a blue info box between "Past checklists" and the heading "Cells".
  - Sentence: "The application can notify you when a cell nears one of its age limits, if the phone allows its notifications; without them, the warnings stay on the home screen and in the checklist."
  - Two text buttons on one row at the right: "Allow notifications" and "Not now".
  - It appears as soon as cell 1 is saved. **Right.**
- **(b) "NOT NOW":**
  - (09) The notice is gone and no dialog opened (window focus: MainActivity).
  - (10, 11) Back to home and into the unit again: still gone.
  - (12) Extra: the settings still show the button after "Not now".
  - (13) After `am force-stop` and a new start: the notice is back. **Right.**
- **(c) THE SETTINGS before any permission (14):**
  - Heading "Cell age reminders".
  - Paragraph: "The application sends a notification when a cell nears one of its age limits. Notifications are turned on or off in the settings of Android; without them, the warnings stay on the home screen."
  - State line "Notifications are not allowed.", the outlined button "Allow notifications", and the row "Notification settings of Android" with the open-in-new icon.
  - Touching the row (15) opened **Android's notification page of this application** (`com.android.settings/.Settings$AppNotificationSettingsActivity`): "CCR Checklist", "All CCR Checklist notifications" (switch off), "You haven't allowed notifications from this app".
  - The back key returns to the settings, unchanged (16). **Right.**
- **(a) "ALLOW":**
  - (17) Android's dialog: "Allow CCR Checklist to send you notifications?", "ALLOW", "DON'T ALLOW". Behind it the notice's first button reads **"Asking the phone…"** and both buttons are greyed.
  - After ALLOW the notice is gone (18) and dumpsys shows `granted=true, flags=[ USER_SET|…]`.
  - (19) Settings: "Notifications are allowed." and the button is gone. **Right.**
  - `dumpsys alarm | grep io.github.arnauddupuis.universalccrchecklist` shows **3** RTC_WAKEUP alarms, each with `origWhen 1823245200000` (2027-10-11 09:00 UTC) and `tag=*walarm*:io.github.arnauddupuis.universalccrchecklist/com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver`. This matches the reviewer's "3 cells without a month of manufacture give 3 scheduled".
  - `dumpsys notification --noredact | grep …` shows only `AppSettings: io.github.arnauddupuis.universalccrchecklist (10120) importance=DEFAULT userSet=true`. No notification is shown for the cells (none is due).
- **(e) THE OTHER WAY (20, 21):** in a new run (Metric), step 26 does **not** say that notifications are refused.
  - It says instead: "The phone will not alert at the end of a timer when it is locked or the application is in the background: alarms at an exact time are not allowed." with "Allow exact alarms".
  - After `appops set … SCHEDULE_EXACT_ALARM allow` (read back `allow`), home and back: "The phone will alert at the end of a timer, also when it is locked or the application is in the background." **Right.**
- **(g) THE SMALL ICON, application in the background (22–25):** "Start timer", the home key at once, a picture 68 s later.
  - **The notification is posted.** In the status bar the small icon is **a rounded box with a tick**, white outline, not a disc (22, zoom 23).
  - In the shade (24, zoom 25): "CCR Checklist • now" with the alerted bell, "End of a timer", "Step 26: 60 s reached.". The icon is the box with a tick on Android's purple disc.
  - dumpsys: `NotificationRecord(… id=2000100026 … importance=4 … channel=timer-end … flags=AUTO_CANCEL … category=alarm vis=PRIVATE)` and `icon=Icon(typ=RESOURCE pkg=io.github.arnauddupuis.universalccrchecklist id=0x7f070067)`. 0x7f070067 is drawable/ic_notification.
  - Channel: `NotificationChannel{mId='timer-end', mName=Timer alerts, mImportance=4, … mAudioAttributes=… usage=USAGE_ALARM …}`. Stats: `isNoisy=true`, `airtimeCount=1`.
  - The heads-up had gone by the time of the picture. **Right.**
- **(e) WITH THE SCREEN LOCKED (26–28):**
  - "Run again", then `KEYCODE_SLEEP` at once; `dumpsys power` read `mWakefulness=Asleep` before and after the wait. I waited 71 s.
  - dumpsys shows a **new** record (0x0225c99a; the first run's was 0x0c4fea76) on `timer-end`, importance 4, the same icon `id=0x7f070067`. Its `when=1796841798010` is 18:43:18 UTC, 61 s after the lock at 18:42:17: **it was posted while asleep**.
  - After `KEYCODE_WAKEUP`, the lock screen (27) shows "End of a timer • now" with the bell, "Step 26: 60 s reached." and the box-with-tick icon.
  - The run was then cancelled: "The checklist is cancelled and is not recorded.". **Right.**
- **THE REFUSAL (29–38):**
  - `pm clear` gave Success. **It erases the unit, its cells and the 3 alarms**, and resets POST_NOTIFICATIONS to granted=false. SCHEDULE_EXACT_ALARM stays `allow`.
  - New unit "Invented Refusal Unit" (INVENTED) and cell 1: the notice is there (30). "Allow notifications", then "DON'T ALLOW" (31).
  - The unit then shows **no notice** (32).
  - Settings (33): "Notifications are not allowed.", the button "Allow notifications", the line "Android did not allow the notifications; they are turned on in the notification settings of Android.", and the row.
  - Touching the settings button: **Android shows its dialog a second time** (34), with "Asking the phone…" behind it.
  - After a second DON'T ALLOW (flags `USER_SET|USER_FIXED`) the screen is the same as 33 (35).
  - Beyond the task, a third touch: **Android shows nothing**. The focus stays on the application and the screen is unchanged after 1 s and after 3 s (36, 37); the line says where to turn them on (38). **Right.**
- **(e) FROM A TIMED STEP (39–45):**
  - Another `pm clear`, unit "Invented Timed Step Unit" (INVENTED) and cell 1. "Not now" was not touched (39).
  - With one cell the checklist does not start: "The checklist did not start: on 2026-12-09, position 2 has no cell installed, position 3 has no cell installed. …" (40). This behaviour is older than this round. I then entered cells 2 and 3 (INVENTED 2026-11-11).
  - Step 26 (41): "The phone will not sound, vibrate or alert at the end of a timer, also when it is locked or the application is in the background: notifications are not allowed." with "Allow notifications".
  - Android's dialog (42), then ALLOW. Without leaving the application the line becomes "The phone will alert at the end of a timer, also when it is locked or the application is in the background." (43). dumpsys alarm already shows 3 alarms of the application.
  - The bar's Back to the unit: **the notice is gone at once** (44), with no leaving the application and no home key. The settings read "Notifications are allowed." with no button (45). **Right.**

## 4. At 200%
- `settings put system font_scale 2.0`, read back `2.0`.
- Notifications not allowed by **a third `pm clear`** (granted=false). Unit "Invented Large Text Unit" and cell 1 (INVENTED) entered at 100% before the switch.
- **The unit with its notice (46, 47):** the sentence on 9 lines. "Allow notifications" is right-aligned on its own row and "Not now" on the row under it, both whole inside the blue box. Nothing is cut sideways. **Right.**
- **The settings (48):** the paragraph on 7 lines, "Notifications are not allowed.", the outlined "Allow notifications", and the row "Notification settings of Android" on two lines with its icon. **Right.** The button's text fills the height of its outline: tight but whole, cosmetic.
- Back to 1.0: `settings put system font_scale 1.0`, read back `1.0`.

## INDEX of the pictures (scratch folder/index.md, whole)
- 01-disclaimer.png: First start after a new installation, normal text size: 'Universal CCR Checklist', 'The application does not replace the manufacturer's procedures or proper rebreather training.', 'Do not show anymore', 'Accept'. No dialog of Android. Right.
- 02-home.png: Home after 'Accept': 'CCR Checklist', Settings gear, 'Your units', 'No unit yet.', 'Add a unit', 'Checklists of the application', 'Sidewinder', Draft banner, 'Predive Checklist'. NO dialog of Android. Right.
- 03-add-unit.png: 'Add a unit': Model 'Sidewinder' chosen, Draft banner, Name 'Invented Package Five Unit' typed (INVENTED), '3 cells', 'Create the unit'. No on-screen keyboard is drawn on this device. Right.
- 04-unit-new.png: Screen of the new unit, no cell entered yet: 'Invented Package Five Unit', 'Sidewinder', '3 cells', Draft banner, 'Checklists', 'Start Predive Checklist', 'Past checklists', 'Cells', 'Cell 1: not entered' 'Enter the cell' x3, 'Correct the unit'. NO reminder notice yet (no cell, nothing waiting). Right (D78 (a): the notice shows only when a reminder waits).
- 05-cell1-filled.png: 'New cell' of the unit, 'Position 1', 'Galvanic cell' chosen, manufacture date empty, installation date '2026-11-11' typed (INVENTED, four weeks before 2026-12-09). Right.
- 06-unit-notice.png: (a) THE NOTICE, right after cell 1 was saved (cells 2 and 3 not yet entered): a blue info box with the i icon between 'Past checklists' and the heading 'Cells': 'The application can notify you when a cell nears one of its age limits, if the phone allows its notifications; without them, the warnings stay on the home screen and in the checklist.' and two text buttons on one row at the right, 'Allow notifications' and 'Not now'. No dialog of Android. Right.
- 07-unit-three-cells.png: The unit scrolled down after the three cells were entered: 'Cell 1/2/3 · Galvanic cell', 'Manufacture date not entered', 'Installed 2026-11-11' (INVENTED), each with the Info 'Its manufacture date is missing: the warning from the manufacture date cannot be shown.' and 'Change the cell'; 'Correct the unit'. Right.
- 08-a-notice-three-cells.png: (a) THE NOTICE with the three cells entered, top of the unit screen: the same blue info box between 'Past checklists' and 'Cells', the sentence on 5 lines, 'Allow notifications' and 'Not now' on one row at its right end. No dialog of Android. Right.
- 09-b-after-not-now.png: (b) Right after 'Not now': the notice is gone, 'Past checklists' is followed by 'Cells'; no dialog of Android (window focus: the application's MainActivity). Right.
- 10-b-home-after-not-now.png: (b) Home screen after the back key from the unit: the unit card 'Invented Package Five Unit', 'Sidewinder', 'Default unit', Draft banner, the three cells each with the Info on the missing manufacture date; 'Start Predive Checklist', 'Add a unit'. No notice on the home screen (D78 puts it on the unit screen only). Right.
- 11-b-unit-back-again.png: (b) The unit opened again from the home screen: still no notice ('Past checklists' then 'Cells'). Right.
- 12-c-settings-after-not-now.png: (c) Settings after 'Not now', before any permission, scrolled to the end: heading 'Cell age reminders', paragraph 'The application sends a notification when a cell nears one of its age limits. Notifications are turned on or off in the settings of Android; without them, the warnings stay on the home screen.', state line 'Notifications are not allowed.', outlined button 'Allow notifications' (kept after 'Not now'), row 'Notification settings of Android' with the open-in-new icon. Right (the paragraph says 'sends' where the notice says 'can notify', and does not name the checklist: the reviewer's point 3, not wrong).
- 13-b-notice-back-after-restart.png: (b) After 'am force-stop' and a new start (disclaimer accepted again), the unit opened: the notice is back, same sentence, 'Allow notifications' and 'Not now'. Right.
- 14-c-settings-before-permission.png: (c) Settings after the restart, before any permission: the section whole, the same as 12: 'Cell age reminders', the paragraph, 'Notifications are not allowed.', 'Allow notifications', 'Notification settings of Android' with the open-in-new icon. No refused line, no failed line. Right.
- 15-c-android-settings-opened.png: (c) The row 'Notification settings of Android' touched: Android's notification page of this application (activity com.android.settings/.Settings$AppNotificationSettingsActivity): 'CCR Checklist', the app icon (black disc, box with a tick), 'All CCR Checklist notifications' with its switch off, 'You haven't allowed notifications from this app'. Right: the page of this application opens directly.
- 16-c-settings-after-back.png: (c) Back key from Android's page: back on the settings of the application, the section unchanged ('Notifications are not allowed.', 'Allow notifications', the row). Right.
- 17-a-android-dialog.png: (a) 'Allow notifications' touched on the unit: Android's dialog 'Allow CCR Checklist to send you notifications?', 'ALLOW', 'DON'T ALLOW'. Behind it, the notice's buttons are greyed and the first reads 'Asking the phone…'. Right.
- 18-a-unit-after-allow.png: (a) After 'ALLOW': back on the unit, the notice is gone ('Past checklists' then 'Cells'); dumpsys package: 'android.permission.POST_NOTIFICATIONS: granted=true'. Right.
- 19-a-settings-after-allow.png: (a) Settings after 'ALLOW' on the unit: 'Cell age reminders', the paragraph, the state line 'Notifications are allowed.', the button 'Allow notifications' is GONE, the row 'Notification settings of Android'. Right.
- 20-e-timed-step-after-allow.png: (e) The other way: a new run (Metric chosen in the first-time dialog), step 26 after the notifications were allowed from the unit's notice: '26. Perform negative check on air (should hold .18/.19)', 'Not answered', 'Duration: 60 s, maximum.', 'Start timer', a grey box with '?' 'The phone will not alert at the end of a timer when it is locked or the application is in the background: alarms at an exact time are not allowed.' and 'Allow exact alarms'. It does NOT say that notifications are refused. Right.
- 21-e-timer-will-alert.png: (e) After 'appops set ... SCHEDULE_EXACT_ALARM allow' (read back 'SCHEDULE_EXACT_ALARM: allow'), HOME and back through the launcher: under 'Start timer' the plain line 'The phone will alert at the end of a timer, also when it is locked or the application is in the background.' Right.
- 22-g-notif-statusbar.png: (e)/(g) Timer of step 26 started ('Start timer'), HOME pressed at once; picture 68 s later: the launcher's home; in the status bar next to '6:41' the small icon of the application: a ROUNDED BOX WITH A TICK (outline, white). dumpsys: posted, channel 'timer-end', importance=4, category=alarm, icon=Icon(typ=RESOURCE ... id=0x7f070067) = drawable/ic_notification (aapt2 dump resources). Right (the heads-up had already gone up: not captured).
- 23-g-statusbar-icon-zoom.png: (g) Crop of 22 enlarged 4x (made with magick from 22, not a screen capture): '6:41' then the rounded box with a tick, outline only, then the icons of the system. Right: no plain disc.
- 24-g-notif-shade.png: (e)/(g) The shade pulled down: 'CCR Checklist • now' with the bell (alerted), 'End of a timer', 'Step 26: 60 s reached.'; its small icon: the box with a tick, white on a purple disc (Android's tint). Right.
- 25-g-shade-icon-zoom.png: (g) Crop of 24 enlarged 3x (magick): the box with a tick in the purple disc next to 'CCR Checklist • now'. Right.
- 26-e-after-timer-end.png: (e) Back in the application after the end: 'Time reached: 1:00.', outlined 'Run again', the will-alert line under it; the status bar keeps the box-with-tick icon (the notification of the first run is still posted). Right.
- 27-e-locked-woken-lockscreen.png: (e) Second run with the screen LOCKED: 'Run again', KEYCODE_SLEEP at once (dumpsys power 'mWakefulness=Asleep' before and after the wait), 71 s waited; dumpsys shows a NEW NotificationRecord (0x0225c99a, the first was 0x0c4fea76) on 'timer-end', importance=4, icon id=0x7f070067, when=1796841798010 (18:43:18 UTC, 61 s after the lock at 18:42:17): posted while asleep. KEYCODE_WAKEUP: the lock screen shows 'End of a timer • now' with the bell, 'Step 26: 60 s reached.', its small icon the box with a tick in a purple disc. Right. (This device has no PIN: the lock screen is the swipe keyguard; 'Set a screen lock' is Android's own notice.)
- 28-e-after-locked-run.png: (e) After 'wm dismiss-keyguard': the run as it was: 'Time reached: 1:00.', 'Run again', the will-alert line. Right.
- 29-r-home-after-pm-clear.png: THE REFUSAL: after 'adb shell pm clear' (Success; it ERASES the data: the unit and its cells are gone, POST_NOTIFICATIONS back to granted=false, the 3 alarms gone; SCHEDULE_EXACT_ALARM stays 'allow'), the disclaimer accepted: home 'No unit yet.', 'Add a unit'. No dialog of Android. Right.
- 30-r-unit-notice.png: THE REFUSAL: new unit 'Invented Refusal Unit' (INVENTED), cell 1 galvanic installed 2026-11-11 (INVENTED): the notice is there, same sentence and two buttons. Right.
- 31-r-android-dialog.png: THE REFUSAL: Android's dialog 'Allow CCR Checklist to send you notifications?', 'ALLOW', 'DON'T ALLOW'; behind it 'Asking the phone…' greyed. Right.
- 32-r-unit-after-refusal.png: THE REFUSAL: after 'DON'T ALLOW' (dumpsys: granted=false, flags now USER_SET): the unit without the notice ('Past checklists' then 'Cells'). Right.
- 33-r-settings-after-refusal.png: THE REFUSAL: settings: 'Cell age reminders', the paragraph, 'Notifications are not allowed.', the button 'Allow notifications' (still there), the line 'Android did not allow the notifications; they are turned on in the notification settings of Android.', the row 'Notification settings of Android'. Right.
- 34-r-settings-second-ask.png: THE REFUSAL: 'Allow notifications' of the settings touched after the refusal: Android SHOWS ITS DIALOG A SECOND TIME ('Allow CCR Checklist to send you notifications?', 'ALLOW', 'DON'T ALLOW'); behind it the button reads 'Asking the phone…' greyed and the refused line is hidden while asking (the section moved down by the height of that line). Right.
- 35-r-settings-after-second-refusal.png: THE REFUSAL: after the second 'DON'T ALLOW' (dumpsys flags now USER_SET|USER_FIXED): the settings again: 'Notifications are not allowed.', 'Allow notifications', the refused line 'Android did not allow the notifications; they are turned on in the notification settings of Android.'; the row 'Notification settings of Android' is cut at the bottom edge (the list kept its scroll offset while the section grew back: scrolling shows it). Right.
- 36-r-settings-third-touch.png: THE REFUSAL, beyond the task: a THIRD touch of 'Allow notifications' after two refusals (USER_FIXED): 1 s later no dialog of Android, the window focus stays on the application; the section unchanged ('Notifications are not allowed.', the button, the refused line). Right (Android shows nothing; the line tells where to turn them on).
- 37-r-settings-third-touch-3s.png: THE REFUSAL: the same 3 s later: still no dialog, the screen unchanged. Right.
- 38-r-settings-end-row.png: THE REFUSAL: the settings scrolled to the end: the section whole with the refused line and the row 'Notification settings of Android' with its icon. Right.
- 39-e2-unit-notice.png: (e) FROM A TIMED STEP: after a second 'pm clear' (POST_NOTIFICATIONS granted=false without USER_SET; SCHEDULE_EXACT_ALARM still 'allow'), new unit 'Invented Timed Step Unit' (INVENTED), cell 1 galvanic installed 2026-11-11 (INVENTED): the notice is there; 'Not now' NOT touched. Right.
- 40-e2-checklist-needs-cells.png: (e) With ONE cell only, 'Start Predive Checklist' (Metric chosen in the first-time dialog) does not start the run: grey box 'The checklist did not start: on 2026-12-09, position 2 has no cell installed, position 3 has no cell installed. A checklist starts only when each cell position of the unit holds exactly one cell installed on the date of the checklist: enter or correct the cells first.', 'Show the cells'; the notice under 'Past checklists'. Right (existing behaviour, not of this round): cells 2 and 3 were then entered (galvanic, 2026-11-11, INVENTED).
- 41-e2-timed-step-not-allowed.png: (e) FROM A TIMED STEP: the run started with the three cells; step 26 with notifications not allowed: grey box 'The phone will not sound, vibrate or alert at the end of a timer, also when it is locked or the application is in the background: notifications are not allowed.' and 'Allow notifications'. Right.
- 42-e2-android-dialog.png: (e) FROM A TIMED STEP: Android's dialog 'Allow CCR Checklist to send you notifications?' over the run. Right.
- 43-e2-timed-step-after-allow.png: (e) FROM A TIMED STEP: after 'ALLOW', without leaving the application: the box is replaced by 'The phone will alert at the end of a timer, also when it is locked or the application is in the background.' (exact alarms were still allowed after pm clear). dumpsys: granted=true; dumpsys alarm: 3 alarms of the application already scheduled (the cell reminders followed without leaving the run). Right.
- 44-e2-unit-after-timed-step-allow.png: (e) FROM A TIMED STEP: the bar's Back from the run to the unit, at once: the NOTICE IS GONE ('Past checklists' then 'Cells'); the unit shows the run in progress ('A checklist is in progress on this unit: Predive Checklist, 2026-12-09.', 'Continue the checklist') and its grey box. Right: nothing else was needed (no leaving the application, no home key).
- 45-e2-settings-allowed.png: (e) FROM A TIMED STEP: the settings then read 'Notifications are allowed.', no button, the row. Right.
- 46-200-unit-top.png: 200% (font_scale read back '2.0'); notifications NOT allowed by a third 'pm clear' (granted=false), unit 'Invented Large Text Unit' and cell 1 (galvanic, 2026-11-11, INVENTED) entered at 100% before the switch: the top of the unit: name, 'Sidewinder', '3 cells', Draft banner, 'Start Predive Checklist', 'Past checklists', the notice begins (its sentence on many lines). Nothing cut sideways. Right.
- 47-200-unit-notice.png: 200%: the notice scrolled into view, whole: the sentence on 9 lines ending 'home screen and in the checklist.', then 'Allow notifications' right-aligned on its own row and 'Not now' right-aligned on the row under it, both whole, inside the blue box; 'Cells' after it. Nothing cut. Right.
- 48-200-settings-end.png: 200%: the settings scrolled to the end: 'Cell age reminders', the paragraph on 7 lines, 'Notifications are not allowed.', the outlined 'Allow notifications' (its text fills the height of the outline, the outline did not grow: tight but whole), the row 'Notification settings of Android' on two lines with the open-in-new icon. Nothing cut sideways. Right (the tight button is cosmetic).

## WHAT STILL LOOKS WRONG, IN THE ORDER A DIVER WOULD MIND
Nothing wrong was found. Three small observations:
1. **The settings paragraph and the notice say different things.** The settings say "The application sends a notification…" and "the warnings stay on the home screen"; the notice says "can notify… if the phone allows its notifications" and "on the home screen and in the checklist" (12, 14). This is the reviewer's "should be corrected" 3. It is a wording difference, not a false statement on screen.
2. **The settings list jumps a little around Android's dialog.** While Android's dialog is up the refused line is hidden, so the section moves. After the answer the line comes back and the row "Notification settings of Android" ends cut at the bottom edge until the diver scrolls (34, 35). Cosmetic.
3. **At 200% the outlined "Allow notifications" button is tight**: its text fills the outline's height (48). It is whole and nothing is cut.

## What I could not do, or did not do
- This device draws no on-screen keyboard. Text was typed with `adb shell input text`.
- The heads-up of the timer notification had gone before the first picture (68 s after the start). The status bar, the shade and the lock screen were photographed.
- No cell-age reminder could be made due: the 3 alarms are for 2027-10-11. Only the timer notification's icon was seen. Its themed or monochrome rendering beyond the status bar, shade and lock screen was not checked.
- The device has no PIN or pattern. "Locked" means the screen asleep with the swipe keyguard.
- The task said "the unit and one cell" for (e) from a timed step, but a checklist does not start until all three positions have a cell (40). I entered cells 2 and 3 for that part.
- The words "Apps" and the fr, de, es and pl paths of the "could not be opened" line were not checked. The row opened Android's page every time, so that line never showed.
- Whether Android's permission dialog pauses and resumes the activity was not measured. The states settled without leaving the application, as seen in 18 and 43.

## The instance
- Started by me: 25789f61-8cbc-4c85-8513-3bc67ccda913, trip-dt-package-5 (recorded in instance.txt in the scratch folder).
- `gmsaas instances stop 25789f61-8cbc-4c85-8513-3bc67ccda913`: exit 0.
- `gmsaas instances list` after the stop, at the first check:
  ```
  UUID                                  NAME             ADB SERIAL    STATE
  ------------------------------------  ---------------  ------------  --------
  d2e32707-e1b8-4ed2-9606-9593fe0f6a9c  demo-android-16  0.0.0.0       RECYCLED
  ```
  Ours is no longer listed. demo-android-16 is not ours and was not touched.

## Git at the end
`git status --short` of the checkout is empty. HEAD is 8f15eed58e1327cbc2b8cfc6d4c4261ea2691a4f.

## Questions for Arnaud
None.
