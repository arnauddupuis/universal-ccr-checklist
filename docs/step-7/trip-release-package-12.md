# Device test of the trip package 12 (commit be2ad37: rounds K13 and K13b)

## Results to read first

1. **Point 7 found a timer end that did not visibly alert. Treat it first.**
   - **Setup.** The age reminders of the three cells were in the shade. I had posted them by allowing notifications at 17:33:31.
   - **What happened.** The timer notification of step 26 was posted 61.0 s after the touch ("End of a timer / Step 26: 60 s reached.", importance=4, channel timer-end, category alarm, isNoisy=true). But:
     - Android grouped it with the reminders: group `g:Aggregate_AlertingSection`, count 4.
     - Android added `SILENT` to its flags: `flags=AUTO_CANCEL|SILENT`, `originalFlags=AUTO_CANCEL`.
     - The shade shows no bell.
     - `mSoundNotificationKey` and `mVibrateNotificationKey` pointed to the reminder of cell 1, not to the timer.
     - `vibrator_manager` logged no ALARM vibration for it.
   - **Control, right after.** I cleared the shade and ran the same timer again. That time it was not grouped and had no SILENT flag. The bell is shown, the sound and vibrate keys point to the timer, and an ALARM vibration was logged at 17:37:21.9 (pictures 43 and 45).
   - **What I cannot say.** I hear no sound on this device, so I cannot confirm that it was silent. I cannot tell which Android mechanism caused it (the grouping or a cooldown).
   - **Not from K13/K13b.** Those rounds change no notification code. Package 11 never met this case: no reminder was in the shade.
   - **Why it matters on the trip.** On his phone, with cells near a limit and their reminders in the shade, the end of the negative check may not sound.
2. **The package.**
   - Its permissions are the same as package 11, with no `android.permission.INTERNET`.
   - Its signer is the same.
   - Android accepted the install over his package: "Performing Streamed Install / Success".
   - The unit, its three cells and run A (in progress, started in the old package) were kept.
3. **The words: right everywhere I looked.** The checked surfaces are the home screen, the screen of the unit, the screen of each cell, row 3 of run A (started in the old package) and row 3 of run B (started in the new package).
   - Cell 1 (galvanic, installation): "Info: Nearing its end of life: on 2026-12-24 it reaches 12 months from its installation."
   - Cell 2 (galvanic, manufacture): "Info: Nearing an age limit: on 2026-12-24 it reaches 18 months from its manufacture."
   - Cell 3 (solid state): "Info: Nearing an age limit: on 2026-12-24 it reaches 5 years from its installation."
   - The home screen and the run say the same line for each cell.
   - The level word, the date and the limit are the same as in the old package. The old package said "Nearing its end of life" for all three.
   - The bare warning beside a millivolt value and in the record reads "Info: Nearing an age limit.".
   - At 200%, and in French at 100%, every line is whole.
4. **Draft notice:** shown on "Change the cell", on "Correct the cell" and on "New cell".
5. The instance is stopped and verified. No file of the checkout changed.

## The checkout

- **Path:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_ffb5687d-b50-1
- **Before:**
  - `git rev-parse --short HEAD` gave `be2ad37`.
  - `GIT_OPTIONAL_LOCKS=0 git status --short` was empty.
- **At the end:**
  - HEAD is be2ad37e6c6abafa8c26126677b9e1c4800859a8.
  - `git status --short` is empty.
  - The main checkout's `git status --short` is empty too. I only read build/trip/universal-ccr-checklist-trip-864f610.apk there.
- **Untracked paths:** the build wrote only git-ignored paths: build/ (with build/app/outputs/flutter-apk/app-release.apk), .dart_tool/ and the ignored android/ build files.

## 1. Checklist files generated again (D70 (a))

- `python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen` exited 0. It wrote app-texts.json, cell-types.json and sidewinder.json.
- `cmp` with assets/checklists/ printed "same" for all three: no difference.
- Logs: 1-generate.log, 1-cmp.log.

## 2. The build

- **Command:** `/home/arnaud/Local_Installs/flutter/bin/flutter build apk --release`, exit 0. Last lines:
  ```
  Running Gradle task 'assembleRelease'...                           62.9s
  ✓ Built build/app/outputs/flutter-apk/app-release.apk (70.0MB)
  ```
- **The package:**
  - build/app/outputs/flutter-apk/app-release.apk: 70027267 bytes, sha256 `d8abc75a565f2f480f817ee8286260ff90f781dfef268163a6184e8839244a7b`.
  - **Copy:** /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-12/universal-ccr-checklist-trip-be2ad37.apk, 70027267 bytes, sha256 `d8abc75a565f2f480f817ee8286260ff90f781dfef268163a6184e8839244a7b`.
- **`aapt2 dump badging`** (build-tools 36.0.0), exit 0:
  - `package: name='io.github.arnauddupuis.universalccrchecklist' versionCode='1' versionName='1.0.0'`
  - `minSdkVersion:'34'`, `targetSdkVersion:'36'`
  - `application-label:'CCR Checklist'`
- **`aapt2 dump permissions`**, exit 0. A `diff` with the log of package 11 is empty (exit 0), and `grep -c INTERNET` gives 0. **No difference, no INTERNET.**
  ```
  package: io.github.arnauddupuis.universalccrchecklist
  uses-permission: name='android.permission.RECEIVE_BOOT_COMPLETED'
  uses-permission: name='android.permission.SCHEDULE_EXACT_ALARM'
  uses-permission: name='android.permission.VIBRATE'
  uses-permission: name='android.permission.POST_NOTIFICATIONS'
  permission: io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION
  uses-permission: name='io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'
  ```
- **`apksigner verify --print-certs`**, exit 0. Besides these lines it printed only Java "restricted method" warnings.
  - `Signer #1 certificate DN: C=US, O=Android, CN=Android Debug`
  - `Signer #1 certificate SHA-256 digest: a95198205ad999f7f152e50013bcd07cbb1efb7cbac7ed6619cf1293dfdbd6c2`
  - This is the same digest as in trip-release-package-11.md.

## The device

- **`gmsaas doctor`:** exit 0, "Authentication OK. Android SDK OK."
- **List before the start:** only `d2e32707-… demo-android-16 0.0.0.0 RECYCLED`. It is not ours and I did not touch it.
- **Start:** `gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb trip-dt-package-12 --max-run-duration 90` exited 0 and gave `a8701451-dfa1-4a73-835a-2724cabffa26`. `instances get` showed it ONLINE.
- **`adbconnect`:** exit 0, localhost:42411. `adb devices` showed `localhost:42411 device`.
- **The device:** Android 16, 570x1230 px at 220 dpi. Clock "Thu Dec 10 17:15:32 GMT 2026".
- I ran `wm dismiss-keyguard` and `svc power stayon true`.
- The instance id is in instance.txt.

## 3. His package first, then the new one over it

- **His package:** /home/arnaud/Code/universal-ccr-checklist/build/trip/universal-ccr-checklist-trip-864f610.apk.
  - sha256 `e966f2a510bde7ca735885939dbeacd660f4029aa674f4880909ee760c79ea57`, as expected.
  - `adb install -r` gave "Performing Streamed Install / Success".
- **What I did in it.** Every value is INVENTED:
  - Accepted the disclaimer.
  - Added the unit "Invented Package Twelve Unit" (Sidewinder, 3 cells).
  - Answered the notifications notice "Not now".
- **The cells.** The dates are the table of round-k13-review.md, "For the device tester": each limit is reached on 2026-12-24, and today is 2026-12-10.
  - **Cell 1:** galvanic, manufacture 2025-12, installation 2025-12-24.
  - **Cell 2:** galvanic, manufacture 2025-06-24, installation 2026-11-10.
  - **Cell 3:** solid state sensor (the form offers this kind), installation 2021-12-24, no manufacture date.
- **The limits the application shows** ("Age limits" on the screen of each cell). Today falls inside the month before exactly one limit of each cell:
  - **Cell 1:** installation "Info from 2026-11-24 / Warning from 2026-12-24"; manufacture "Info from 2027-05-28 / Warning from 2027-06-28".
  - **Cell 2:** installation "Info from 2027-10-10 / Warning from 2027-11-10"; manufacture "Info from 2026-11-24 / Warning from 2026-12-24".
  - **Cell 3:** installation "Info from 2026-11-24 / Warning from 2026-12-24"; manufacture "Not decided yet (question cell-types.Q2).".
- **In the old package** (pictures 06 to 10, 12), every line reads "Info: Nearing its end of life: on 2026-12-24 it reaches …":
  - "12 months from its installation." (cell 1)
  - "18 months from its manufacture." (cell 2)
  - "5 years from its installation." (cell 3)
  - Cell 3 also has "Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown."
  - This holds on the home screen, on the unit, on each cell and in row 3 of the run.
- **Run A:** "Predive Checklist" started with Metric, location "Invented Reef Twelve A". I took a picture of its row 3 and left it in progress with the home key.
- **Install over:** `adb install -r` of the new package gave:
  ```
  Performing Streamed Install
  Success
  ```
  versionCode=1, firstInstallTime 17:15:45, lastUpdateTime 17:21:26.
- **What was kept.** The disclaimer came back ("Do not show anymore" was never ticked). After "Accept", the application opened run A with "Invented Reef Twelve A". The home screen showed "Checklist in progress: Predive Checklist, Invented Package Twelve Unit, 2026-12-10". The unit and its three cells were kept with their dates. **Right.**
- **Seen:** the unit's notifications notice ("Allow notifications" / "Not now") was shown again after the install over, although it had been answered "Not now" in the old package.

## Index of the pictures (index.md, whole)

Folder: /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-12. Every value typed is INVENTED.

- 01-old-disclaimer.png: OLD package 864f610 (his), fresh install, font_scale 1.0: 'Universal CCR Checklist', 'The application does not replace the manufacturer's procedures or proper rebreather training.', 'Do not show anymore' (not ticked), 'Accept'. Right.
- 02-add-unit.png: OLD package: 'Add a unit', 'Sidewinder' chosen, Draft notice 'Draft, not validated: do not use it for a dive', 'Name' 'Invented Package Twelve Unit' (INVENTED), '3 cells', 'Create the unit'. Right.
- 03-old-cell1-filled.png: OLD package: 'New cell', 'Unit: Invented Package Twelve Unit', Draft notice, 'Position 1', 'Galvanic cell' chosen, 'Manufacture date, optional' '2025-12', 'Installation date, optional' '2025-12-24' (both INVENTED, the K13 review's table). Right.
- 04-old-cell2-filled.png: OLD package: 'New cell', 'Position 2', 'Galvanic cell' chosen, manufacture '2025-06-24', installation '2026-11-10' (INVENTED, the K13 review's table). Right.
- 05-old-cell3-filled.png: OLD package: 'New cell', 'Position 3', 'Solid state sensor' chosen (the form offers it), manufacture EMPTY, installation '2021-12-24' (INVENTED, the K13 review's table). Right.
- 06-old-unit-cells.png: OLD package, the screen of the unit, scrolled to its cells: 'Cell 1 · Galvanic cell / Made 2025-12 / Installed 2025-12-24' 'Info: Nearing its end of life: on 2026-12-24 it reaches 12 months from its installation.'; 'Cell 2 · Galvanic cell / Made 2025-06-24 / Installed 2026-11-10' 'Info: Nearing its end of life: on 2026-12-24 it reaches 18 months from its manufacture.'; 'Cell 3 · Solid state sensor / Manufacture date not entered / Installed 2021-12-24' 'Info: Nearing its end of life: on 2026-12-24 it reaches 5 years from its installation.' (the old words for all three, as expected). Right for the old package.
- 07-old-home.png: OLD package, the home screen: unit card 'Invented Package Twelve Unit / Sidewinder / Default unit', Draft notice; 'Cell 1 · Galvanic cell' 'Info: Nearing its end of life: on 2026-12-24 it reaches 12 months from its installation.'; 'Cell 2 · Galvanic cell' 'Info: Nearing its end of life: on 2026-12-24 it reaches 18 months from its manufacture.'; 'Cell 3 · Solid state sensor' 'Info: Nearing its end of life: on 2026-12-24 it reaches 5 years from its installation.' and 'Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.'. Right for the old package.
- 08-old-cell1-screen.png: OLD package, the screen of cell 1: 'Cell 1 · Galvanic cell', 'Unit: Invented Package Twelve Unit', Draft notice, 'Made 2025-12', 'Installed 2025-12-24', 'Today': 'Info: Nearing its end of life: on 2026-12-24 it reaches 12 months from its installation.'; 'Age limits': 'Counted from the installation date / Info from 2026-11-24 / Warning from 2026-12-24'; 'Counted from the manufacture date / Info from 2027-05-28 / Warning from 2027-06-28'. Today 2026-12-10 lies between Info and Warning of the installation limit only. Right.
- 09-old-cell2-screen.png: OLD package, the screen of cell 2: 'Cell 2 · Galvanic cell', Draft notice, 'Made 2025-06-24', 'Installed 2026-11-10', 'Today': 'Info: Nearing its end of life: on 2026-12-24 it reaches 18 months from its manufacture.'; 'Age limits': installation 'Info from 2027-10-10 / Warning from 2027-11-10'; manufacture 'Info from 2026-11-24 / Warning from 2026-12-24'. Today 2026-12-10 is inside the month before the manufacture limit only. Right for the old package.
- 10-old-cell3-screen.png: OLD package, the screen of cell 3: 'Cell 3 · Solid state sensor', Draft notice, 'Manufacture date not entered', 'Installed 2021-12-24', 'Today': 'Info: Nearing its end of life: on 2026-12-24 it reaches 5 years from its installation.', 'Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.'; 'Age limits': installation 'Info from 2026-11-24 / Warning from 2026-12-24'; manufacture 'Not decided yet (question cell-types.Q2).'. Right for the old package (seen: the missing-date line speaks of a warning from the manufacture date that is not decided).
- 11-old-runA-top.png: OLD package: 'Start Predive Checklist on Invented Package Twelve Unit', 'Metric' chosen: run A, '0 / 34', 'Diver:', 'Date:' 2026-12-10, 'Time (HH:MM)' 17:20, 'Dive Location:' 'Invented Reef Twelve A' (INVENTED, focus), 'Planned Depth:' 'Value m' 'Optional', 'Planned Set Point:' 'Value bar' 'Optional', 'Today's Dive Number:'. Right.
- 12-old-runA-ages.png: OLD package, run A, row '3. Check age of sensors', 'Not answered': 'Cell 1: 11 months, installed on 2025-12-24' 'Info: Nearing its end of life: on 2026-12-24 it reaches 12 months from its installation.'; 'Cell 2: 1 month, installed on 2026-11-10' 'Info: Nearing its end of life: on 2026-12-24 it reaches 18 months from its manufacture.'; 'Cell 3: 59 months, installed on 2021-12-24' 'Info: Nearing its end of life: on 2026-12-24 it reaches 5 years from its installation.', 'Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.'. The old words, the same as the old home screen. Right for the old package.
- 13-old-runA-ages-below.png: OLD package, run A, the end of row 3: cell 3's two Info lines (as in 12), then step 4 'Turn on computer, note millivolts...' 'Not answered', 'Linearity Worksheet', 'Cell 1' 'MV' field 'mV' 'Required'. No grey 'Not decided yet' note under cell 3 in the old package. Right.
- 14-new-first-screen.png: NEW package be2ad37 installed over (adb install -r: 'Performing Streamed Install / Success'), first start: the disclaimer again ('Do not show anymore' was never ticked), 'Accept'. Right.
- 15-new-after-accept.png: NEW package, after 'Accept': the application opens run A by itself, '0 / 34', 'Dive Location:' 'Invented Reef Twelve A' KEPT (INVENTED), 'Planned Depth:', 'Planned Set Point:', 'Today's Dive Number:', 'Dive Buddy:', step 1. Right.
- 16-new-runA-ages.png: NEW package, run A (started in the OLD package), row '3. Check age of sensors', 'Not answered': 'Cell 1: 11 months, installed on 2025-12-24' 'Info: Nearing its end of life: on 2026-12-24 it reaches 12 months from its installation.'; 'Cell 2: 1 month, installed on 2026-11-10' 'Info: Nearing an age limit: on 2026-12-24 it reaches 18 months from its manufacture.'; 'Cell 3: 59 months, installed on 2021-12-24' 'Info: Nearing an age limit: on 2026-12-24 it reaches 5 years from its installation.', 'Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.'. Level, dates and limits as in picture 12. No grey 'Not decided yet' note. Right.
- 17-new-home.png: NEW package, the home screen (top, not in the picture: 'Checklist in progress: Predive Checklist, Invented Package Twelve Unit, 2026-12-10', 'Continue the checklist'), scrolled to the unit card: 'Invented Package Twelve Unit / Sidewinder / Default unit', Draft notice; 'Cell 1 · Galvanic cell' 'Info: Nearing its end of life: on 2026-12-24 it reaches 12 months from its installation.'; 'Cell 2 · Galvanic cell' 'Info: Nearing an age limit: on 2026-12-24 it reaches 18 months from its manufacture.'; 'Cell 3 · Solid state sensor' 'Info: Nearing an age limit: on 2026-12-24 it reaches 5 years from its installation.', 'Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.'; 'Add a unit'. The same lines as row 3 of the run (picture 16). Right.
- 18-new-unit-cells.png: NEW package, the screen of the unit (its top, in dump 18-new-unit-top: 'A checklist is in progress on this unit. Until it is completed, aborted or cancelled, its cells, its number of cells and its options cannot be changed, ...', 'Continue the checklist', and the notifications notice again with 'Allow notifications' 'Not now'), scrolled to the cells: 'Cell 1 · Galvanic cell / Made 2025-12 / Installed 2025-12-24' 'Info: Nearing its end of life: on 2026-12-24 it reaches 12 months from its installation.'; 'Cell 2 · Galvanic cell / Made 2025-06-24 / Installed 2026-11-10' 'Info: Nearing an age limit: on 2026-12-24 it reaches 18 months from its manufacture.'; 'Cell 3 · Solid state sensor / Manufacture date not entered / Installed 2021-12-24' 'Info: Nearing an age limit: on 2026-12-24 it reaches 5 years from its installation.'. Right.
- 19-new-cell1-screen.png: NEW package, the screen of cell 1: 'Cell 1 · Galvanic cell', Draft notice, 'Made 2025-12', 'Installed 2025-12-24', 'Today': 'Info: Nearing its end of life: on 2026-12-24 it reaches 12 months from its installation.'; 'Age limits' as in picture 8 (installation Info from 2026-11-24 / Warning from 2026-12-24; manufacture Info from 2027-05-28 / Warning from 2027-06-28). Right.
- 20-new-cell2-screen.png: NEW package, the screen of cell 2: 'Cell 2 · Galvanic cell', Draft notice, 'Made 2025-06-24', 'Installed 2026-11-10', 'Today': 'Info: Nearing an age limit: on 2026-12-24 it reaches 18 months from its manufacture.'; 'Age limits' as in picture 9 (installation Info from 2027-10-10 / Warning from 2027-11-10; manufacture Info from 2026-11-24 / Warning from 2026-12-24). Right.
- 21-new-cell3-screen.png: NEW package, the screen of cell 3: 'Cell 3 · Solid state sensor', Draft notice, 'Manufacture date not entered', 'Installed 2021-12-24', 'Today': 'Info: Nearing an age limit: on 2026-12-24 it reaches 5 years from its installation.', 'Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.'; 'Age limits': installation 'Info from 2026-11-24 / Warning from 2026-12-24'; manufacture 'Not decided yet (question cell-types.Q2).'. Right.
- 22-new-correct-cell3-form.png: NEW package, point 6, the form 'Correct the cell' of cell 3 (a run in progress): 'Unit: Invented Package Twelve Unit', the Draft notice 'Draft, not validated: do not use it for a dive', 'Position' 1/2/3 (3 chosen), 'Cell type' 'Solid state sensor' chosen, manufacture empty, installation '2021-12-24'. Left with the back key, nothing saved. Right (the notice is shown).
- 23-new-change-cell3.png: NEW package, point 6, the screen 'Change the cell' of cell 3 (opened while a run is in progress): 'Unit: Invented Package Twelve Unit', the Draft notice 'Draft, not validated: do not use it for a dive', 'Cell in place' 'Cell 3 · Solid state sensor' 'Installed 2021-12-24', 'The cell in place is recorded as removed on this date, and the new cell as installed on the same date.', 'Date of the change' '2026-12-10', 'Type of the new cell' (Solid state sensor chosen), 'Manufacture date of the new cell, optional', 'Change the cell'. Left with the back key, nothing saved. Right (the notice is shown).
- 24-new-runA-mv-cell1.png: NEW package, run A, step 4 'Linearity Worksheet': '10.3' (INVENTED) typed in 'Cell 1' 'MV', '/ .21: —', 'Actual:', '%:', then the bare warning beside the value: 'Info: Nearing an age limit.' (cell 1, the galvanic cell near its installation limit); cells 2 and 3 empty ('Required'). Right (D101 (b): the bare sentence stays neutral).
- 25-new-runA-abort-dialog.png: NEW package, run A: menu 'Abort / Do not dive': dialog 'Abort this checklist?', 'It is recorded as "Aborted / Do not dive" and can no longer be changed.', 'Reason (optional)' 'Invented reason for the test' (INVENTED), 'Abort / Do not dive', 'Back to the checklist'. Right.
- 26-new-after-abort.png: NEW package: after 'Abort / Do not dive': back on the unit, the message 'The checklist is aborted and is kept in the past checklists.'; 'Start Predive Checklist', 'Past checklists', the notifications notice, the cells. Run A is CLOSED (aborted). Right.
- 27-new-recA-warning.png: NEW package, the record of run A (aborted), row 3 and step 4: 'Cell 1: 11 months, installed on 2025-12-24', 'Cell 2: 1 month, installed on 2026-11-10', 'Cell 3: 59 months, installed on 2021-12-24' with NO age line (a record shows none), the note 'These installation dates and ages are computed from the cells as they are recorded today: they are not stored with this checklist.'; step 4 'Cell 1' 'MV: 10.3 mV' and the recorded warning 'Info: Nearing an age limit.'. History: '2026-12-10 17:20 / Predive Checklist / Aborted / Do not dive / 1 warning recorded'. Right (D101 (b)).
- 28-new-runB-ages.png: NEW package, run B (the SECOND checklist, started in the new package after run A was ABORTED; location 'Invented Reef Twelve B', INVENTED), row '3. Check age of sensors', 'Not answered': 'Cell 1: 11 months, installed on 2025-12-24' 'Info: Nearing its end of life: on 2026-12-24 it reaches 12 months from its installation.'; 'Cell 2: 1 month, installed on 2026-11-10' 'Info: Nearing an age limit: on 2026-12-24 it reaches 18 months from its manufacture.'; 'Cell 3: 59 months, installed on 2021-12-24' 'Info: Nearing an age limit: on 2026-12-24 it reaches 5 years from its installation.', 'Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.'. The same lines as the home screen (17) and run A (16). Right.
- 29-200-runB-ages-1.png: Point 5, 200% (font_scale read back '2.0'), English, run B row 3, part 1: '3. Check age of sensors' (two lines), 'Not answered', 'Cell 1: 11 months, installed on 2025-12-24', the box 'Info: Nearing its end of life: on 2026-12-24 it reaches 12 months from its installation.' WHOLE (six lines), 'Cell 2: 1 month, installed on 2026-11-10', its box begins (cut only by the edge of the screen, continued in 30). Right.
- 30-200-runB-ages-2.png: Point 5, 200%, English, run B row 3, part 2: the end of cell 1's box ('installation.'), 'Cell 2: 1 month, installed on 2026-11-10', the box 'Info: Nearing an age limit: on 2026-12-24 it reaches 18 months from its manufacture.' WHOLE (six lines), 'Cell 3: 59 months, installed on 2021-12-24', its box begins (cut only by the edge of the screen). Right.
- 31-200-runB-ages-3.png: Point 5, 200%, English, run B row 3, part 3: 'Cell 3: 59 months, installed on 2021-12-24', the box 'Info: Nearing an age limit: on 2026-12-24 it reaches 5 years from its installation.' WHOLE (six lines), then 'Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.' (its last word 'shown.' at the edge of the screen; the dump gives the whole text). Nothing cut inside a box. Right.
- 32-200-unit-cells-1.png: Point 5, 200%, English, the screen of the unit, part 1: 'Cell 1 · Galvanic cell / Made 2025-12 / Installed 2025-12-24', the box 'Info: Nearing its end of life: on 2026-12-24 it reaches 12 months from its installation.' WHOLE (four lines), 'Change the cell'; 'Cell 2 · Galvanic cell / Made 2025-06-24 / Installed 2026-11-10', the box 'Info: Nearing an age limit: on 2026-12-24 it reaches 18 months from its manufacture.' WHOLE. Right.
- 33-200-unit-cells-2.png: Point 5, 200%, English, the screen of the unit, part 2: cell 2's box whole again, 'Change the cell'; 'Cell 3 · Solid state sensor / Manufacture date not entered / Installed 2021-12-24', the box 'Info: Nearing an age limit: on 2026-12-24 it reaches 5 years from its installation.' WHOLE (four lines); then the missing-date box begins at the edge of the screen. Right.
- 34-200-home-1.png: Point 5, 200%, English, the home screen, unit card part 1: Draft notice, 'Cell 1 · Galvanic cell' box 'Info: Nearing its end of life: on 2026-12-24 it reaches 12 months from its installation.' WHOLE; 'Cell 2 · Galvanic cell' box 'Info: Nearing an age limit: on 2026-12-24 it reaches 18 months from its manufacture.' WHOLE; 'Cell 3 · Solid state sensor', its box begins at the edge of the screen. Right.
- 35-200-home-2.png: Point 5, 200%, English, the home screen, unit card part 2: cell 2's box whole again; 'Cell 3 · Solid state sensor' box 'Info: Nearing an age limit: on 2026-12-24 it reaches 5 years from its installation.' WHOLE; 'Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.' WHOLE; the end of the card. Nothing cut. Right.
- 36-settings-francais.png: Point 5: font_scale back to 1.0 (read back '1.0'); the settings of the application, 'Language': 'Français' chosen (the setting before: 'Same as the phone (English)'); the screen is now French: 'Réglages', 'Thème', 'Métrique ou impérial', 'Langue', 'Comme le téléphone (English)', 'English', 'Français' (chosen, at the edge of the screen; checked in the dump). Right.
- 37-fr-home.png: Point 5, FRENCH at 100%, the home screen, unit card: 'Cellule 1 · Galvanic cell' 'Information : Approche de sa fin de vie : le 2026-12-24, elle atteint 12 mois depuis son installation.'; 'Cellule 2 · Galvanic cell' 'Information : Approche d'une limite d'âge : le 2026-12-24, elle atteint 18 mois depuis sa fabrication.'; 'Cellule 3 · Solid state sensor' 'Information : Approche d'une limite d'âge : le 2026-12-24, elle atteint 5 ans depuis son installation.', 'Information : Sa date de fabrication manque : l'avertissement lié à la date de fabrication ne peut pas être affiché.'; 'Ajouter un recycleur'. Right (seen: the names of the cell types stay in English).
- 38-fr-unit-cells.png: Point 5, FRENCH at 100%, the screen of the unit ('Recycleur'), the cells: 'Cellule 1 · Galvanic cell / Fabriquée en 2025-12 / Installée le 2025-12-24' 'Information : Approche de sa fin de vie : le 2026-12-24, elle atteint 12 mois depuis son installation.'; 'Cellule 2 · Galvanic cell / Fabriquée le 2025-06-24 / Installée le 2026-11-10' 'Information : Approche d'une limite d'âge : le 2026-12-24, elle atteint 18 mois depuis sa fabrication.'; 'Cellule 3 · Solid state sensor / Date de fabrication non saisie / Installée le 2021-12-24' 'Information : Approche d'une limite d'âge : le 2026-12-24, elle atteint 5 ans depuis son installation.', then 'Information : Sa date de fabrication manque : ...' (at the edge; whole in the dump). Right.
- 39-fr-runB-ages.png: Point 5, FRENCH at 100%, run B row '3. Check age of sensors' (the step text is shipped content, in English), 'Sans réponse': 'Cellule 1 : 11 mois, installée le 2025-12-24' 'Information : Approche de sa fin de vie : le 2026-12-24, elle atteint 12 mois depuis son installation.'; 'Cellule 2 : 1 mois, installée le 2026-11-10' 'Information : Approche d'une limite d'âge : le 2026-12-24, elle atteint 18 mois depuis sa fabrication.'; 'Cellule 3 : 59 mois, installée le 2021-12-24' 'Information : Approche d'une limite d'âge : le 2026-12-24, elle atteint 5 ans depuis son installation.', 'Information : Sa date de fabrication manque : ...' (whole in the dump). The same lines as the French unit and home screens. Right.
- 40-back-english.png: Point 5: the language set back to 'Same as the phone (English)' (the setting before), font_scale 1.0: 'Settings', 'Metric or Imperial' (Metric), 'Language' 'Same as the phone (English)' chosen. Right.
- 41-step26-not-allowed.png: Point 7, NEW package, run B, step 26 (the shortest timed step): '26. Perform negative check on air (should hold .18/.19)', 'Not answered', 'Duration: 60 s, maximum.', 'Start timer', grey note 'The phone will not sound, vibrate or alert at the end of a timer, also when it is locked or the application is in the background: notifications are not allowed.', 'Allow notifications', '(Longer is not necessary and will damage the diaphragm.)'. Right (not yet allowed).
- 42-step26-will-alert.png: Point 7: after 'Allow notifications' answered 'ALLOW' in Android's dialog (POST_NOTIFICATIONS granted=true, USER_SET), 'appops set ... SCHEDULE_EXACT_ALARM allow' (read back 'SCHEDULE_EXACT_ALARM: allow'), home key and back through the launcher: step 26 'Duration: 60 s, maximum.', 'Start timer', 'The phone will alert at the end of a timer, also when it is locked or the application is in the background.'. Right.
- 43-notif-shade.png: Point 7 (application in the background): 'Start timer' of step 26 touched at 17:33:49.04 (device clock), the home key at once; the shade at 17:35: ONE group 'CCR Checklist • now' with the count '4': 'End of a timer  Step 26: 60 s reached.', then 'Invented Package Twelve Unit: cell 3 nears an ag…', '… cell 2 nears an ag…', '… cell 1 nears an ag…' (the three age reminders, posted at 17:33:31-32 when the notifications were allowed). NO bell icon. dumpsys: importance=4, channel=timer-end, category=alarm, when=17:34:50.009 (61.0 s after the touch), isNoisy=true, BUT flags=AUTO_CANCEL|SILENT with originalFlags=AUTO_CANCEL (SILENT added by Android, autogroup 'g:Aggregate_AlertingSection'), and mSoundNotificationKey / mVibrateNotificationKey = the cell 1 reminder (id 1), not the timer (id 2000100026). Posted: yes. Alerted audibly: NOT shown; see the control in 44-45; vibrator_manager shows NO ALARM vibration near 17:34:50 (only a NOTIFICATION one at 17:33:32, the reminders).
- 44-control-step26-before.png: Point 7, control: after 'Clear all' in the shade (0 notifications of the application left, read with dumpsys) and back in the application: step 26 'Run again', 'Time reached: 1:00.' (the end of the first run, recorded while in the background), the alert line. Right.
- 45-control-notif-shade.png: Point 7, CONTROL with no other notification of the application in the shade: 'Run again' of step 26 touched at 17:36:20.64, the home key at once; the shade: 'CCR Checklist • now' WITH the bell icon, 'End of a timer', 'Step 26: 60 s reached.' (alone, not grouped). dumpsys: importance=4, channel=timer-end, category=alarm, when=17:37:21.004 (60.4 s after the touch), flags=AUTO_CANCEL (no SILENT), mSoundNotificationKey and mVibrateNotificationKey = the timer (id 2000100026); vibrator_manager: an ALARM vibration at 17:37:21.909 (ignored_unsupported: this device has no vibrator). Right: alone, the timer alerts. Compare 43.
- 46-new-newcell-form.png: Point 6, NEW package, the form 'New cell': a second unit 'Invented Second Unit' (INVENTED, Sidewinder, 3 cells) was added only to reach this form; 'Enter cell 1': 'New cell', 'Unit: Invented Second Unit', the Draft notice 'Draft, not validated: do not use it for a dive', 'Position 1', 'Cell type' (none chosen), the two date fields, 'Save the cell'. Left with the back key, nothing saved. Right (the notice is shown).
- 18-new-unit-top.png: NEW package, the top of the screen of the unit after the install over: 'Invented Package Twelve Unit / Sidewinder / 3 cells', Draft notice, grey note 'A checklist is in progress on this unit. Until it is completed, aborted or cancelled, its cells, its number of cells and its options cannot be changed, and the unit cannot be archived or deleted.', 'A checklist is in progress on this unit: Predive Checklist, 2026-12-10.', 'Continue the checklist', 'Past checklists', the notifications notice again ('Allow notifications', 'Not now'; it had been answered 'Not now' in the OLD package). Right (seen: the notice is shown again after the install over).

## 4. The words in the new package

The lines are quoted whole from `uiautomator dump`. The level, the date and the limit are the same as in the old package (pictures 06 to 12); only the words changed.

| Where | Cell 1 (galvanic, installation) | Cell 2 (galvanic, manufacture) | Cell 3 (solid state, installation) | Verdict |
|---|---|---|---|---|
| Home (17) | "Info: Nearing its end of life: on 2026-12-24 it reaches 12 months from its installation." | "Info: Nearing an age limit: on 2026-12-24 it reaches 18 months from its manufacture." | "Info: Nearing an age limit: on 2026-12-24 it reaches 5 years from its installation." | right |
| Unit (18) | same | same | same | right |
| Cell screen (19, 20, 21) | same, under "Today" | same | same | right |
| Run A, row 3: started in the OLD package (16) | same | same | same | right |
| Run B, row 3: second checklist, started in the NEW package after run A was **aborted** (28) | same | same | same | right |

- **The home screen and the run say the same line for each cell:** yes, word for word.
- **Cell 3 everywhere** also has "Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown."
- **The grey note "Not decided yet (question cell-types.Q2)."** that the reviewer reports under a solid state sensor did **not** appear in row 3, in either package. Cell 3 has no manufacture date here, and the missing-date line stands in its place.
- **Bare warning beside a value:**
  - Run A, step 4, Linearity Worksheet: I typed "10.3" (INVENTED) in Cell 1 MV. The line beside it reads **"Info: Nearing an age limit."** (picture 24). **Right.**
  - The record of the aborted run A shows "MV: 10.3 mV" and **"Info: Nearing an age limit."**. Its row 3 shows the cells with no age line (picture 27). **Right.**
  - The final confirmation was not reached.

## 5. At 200%, then French at 100%

- **200%:** `settings put system font_scale 2.0`, read back "2.0".
  - Row 3 of run B (pictures 29 to 31): each box is whole, six lines per box.
  - The unit (32, 33) and the home screen (34, 35): each box is whole, four lines per box.
  - A box is cut only by the edge of the screen at a scroll position, and the next picture shows the rest. **Right.**
  - Back to 1.0, read back "1.0".
- **French** ("Français" in the app's settings, picture 36). The three lines are the same on the unit (38), in run B (39) and on the home screen (37):
  - "Information : Approche de sa fin de vie : le 2026-12-24, elle atteint 12 mois depuis son installation."
  - "Information : Approche d'une limite d'âge : le 2026-12-24, elle atteint 18 mois depuis sa fabrication."
  - "Information : Approche d'une limite d'âge : le 2026-12-24, elle atteint 5 ans depuis son installation."
  - **Right.**
  - Then I set it back to "Same as the phone (English)", the setting before (picture 40).

## 6. The draft notice

"Draft, not validated: do not use it for a dive" is shown on:
- "Correct the cell" (22);
- "Change the cell" (23);
- "New cell" (46, on a second invented unit, "Invented Second Unit"; nothing saved).

I saved nothing on 22 and 23. **Right.**

## 7. A timer still alerts

- **Setup (run B, step 26 "Duration: 60 s, maximum.", the shortest timed step):**
  - "Allow notifications" opened Android's dialog, which I answered ALLOW (`POST_NOTIFICATIONS: granted=true, flags=[ USER_SET|…]`).
  - `appops set … SCHEDULE_EXACT_ALARM allow`, read back "SCHEDULE_EXACT_ALARM: allow".
  - Home key and back: "The phone will alert at the end of a timer, also when it is locked or the application is in the background." (picture 42).
- **Run 1, with the three age reminders in the shade.** The reminders were posted at 17:33:31-32, when notifications were allowed: "Invented Package Twelve Unit: cell N nears an age limit".
  - I touched "Start timer" at 17:33:49.04 and pressed home at once.
  - **A notification was posted** at 17:34:50.009, 61.0 s after the touch.
  - The shade (picture 43) shows one group of 4: "End of a timer  Step 26: 60 s reached." and the three reminders. **No bell.**
  - `dumpsys notification --noredact | grep -A 12 io.github.arnauddupuis.universalccrchecklist`, the timer record (abridged; whole in 7-notif.log and 7-notif-full.log):
    ```
    NotificationRecord(0x06db2b70: pkg=io.github.arnauddupuis.universalccrchecklist user=UserHandle{0} id=2000100026 tag=null importance=4 key=0|io.github.arnauddupuis.universalccrchecklist|2000100026|null|10120: Notification(channel=timer-end shortcut=null contentView=null vibrate=null sound=null defaults=0 flags=AUTO_CANCEL|SILENT color=0x00000000 category=alarm vis=PRIVATE))
      flags=AUTO_CANCEL|SILENT
      originalFlags=AUTO_CANCEL
      groupKey=0|io.github.arnauddupuis.universalccrchecklist|g:Aggregate_AlertingSection
      when=1796924090009/1796924090009
      android.title=String (End of a timer)
      android.text=String (Step 26: 60 s reached.)
      stats=SingleNotificationStats{... requestedImportance=4, naturalImportance=4, isNoisy=true}
      mIsInterruptive=true
    mSoundNotificationKey=0|io.github.arnauddupuis.universalccrchecklist|1|null|10120
    mVibrateNotificationKey=0|io.github.arnauddupuis.universalccrchecklist|1|null|10120
    ```
  - `dumpsys vibrator_manager` shows only one NOTIFICATION vibration, at 17:33:32 (the reminders), and no ALARM vibration near 17:34:50.
  - **Verdict: posted, but there is no evidence it alerted, and there is evidence it was silenced.**
- **Run 2, the control.** I chose "Clear all" in the shade; dumpsys then showed 0 notifications of the app.
  - I touched "Run again" at 17:36:20.64 and pressed home at once.
  - The notification was posted at 17:37:21.004, 60.4 s after the touch.
  - The shade (picture 45) shows "CCR Checklist • now" **with the bell**, "End of a timer", "Step 26: 60 s reached.".
  - dumpsys: `flags=AUTO_CANCEL`, `originalFlags=AUTO_CANCEL`, its own groupKey, `mSoundNotificationKey=…|2000100026|…`, `mVibrateNotificationKey=…|2000100026|…`.
  - vibrator_manager: `ALARM: 12-10 17:37:21.909 | effect | ignored_unsupported`. The device has no vibrator.
  - **Right.**

## WHAT STILL LOOKS WRONG, IN THE ORDER A DIVER WOULD MIND

1. **The end of a timer may not sound when the age reminders are in the shade** (point 7, pictures 43 and 45).
   - Android grouped the timer notification with the three reminders and marked it SILENT. Its sound and vibration keys stayed on a reminder.
   - Alone, the same timer alerted.
   - On the trip his cells may be near a limit, with their reminders in the shade, so this is a likely situation.
   - This does not come from K13/K13b. It was not met in package 11's test.
2. **A missing-date line under a solid state sensor talks of "the warning from the manufacture date"**, while "Age limits" says that limit is "Not decided yet (question cell-types.Q2)." (pictures 10 and 21). This was already so before; I state nothing about which is right.
3. **Two wordings for the same cell in one checklist.** Cell 1 reads "Nearing its end of life: …" in row 3 and "Nearing an age limit." beside its millivolt value. D101 (a) and (b) give exactly this.
4. **"Change the cell" is offered, and its form opens, while a run is in progress.** The unit says that the cells "cannot be changed" until the run ends. I did not save, so I did not see the refusal.
5. **The notifications notice of the unit came back after the install over**, although it had been answered "Not now".
6. **In French, the cell type names stay in English** ("Galvanic cell", "Solid state sensor"), and so does the step text "3. Check age of sensors". These come from the shipped content.
7. Every package still has versionCode 1 (D92 (c), known).

## What I could not do, and why

- **The keyboard:** this cloud device draws no on-screen keyboard. I typed with `adb shell input text` and closed the field with the escape key.
- **The sound:** I cannot hear the device, and it has no vibrator. Whether run 1 of point 7 made a sound is judged only from dumpsys and the bell icon.
- **Not done:**
  - I did not repeat the grouped case a second time, nor test it with the screen asleep.
  - I did not run the old package with the reminders in the shade, so I cannot say whether 864f610 behaves the same. Its timer code is not changed by these rounds.
- **The final confirmation** was not reached. I did not complete a run, as the brief says. I quoted the bare warning from the worksheet and from the record of run A instead.

## The instance

- `gmsaas instances stop a8701451-dfa1-4a73-835a-2724cabffa26` exited 0.
- `gmsaas instances list` after the stop:
  ```
  UUID                                  NAME             ADB SERIAL    STATE
  ------------------------------------  ---------------  ------------  --------
  d2e32707-e1b8-4ed2-9606-9593fe0f6a9c  demo-android-16  0.0.0.0       RECYCLED
  ```
- trip-dt-package-12 is no longer listed. demo-android-16 is not ours and I did not touch it.
- Before the stop, font_scale was 1.0 and the language "Same as the phone (English)".

## Checkout at the end

- `GIT_OPTIONAL_LOCKS=0 git status --short` in the worktree is empty. HEAD is be2ad37e6c6abafa8c26126677b9e1c4800859a8.
- The main checkout's `git status --short` is empty.

## Files

Everything is in /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-12 (73 MB):
- the package copy universal-ccr-checklist-trip-be2ad37.apk;
- index.md and the 47 pictures;
- the logs: 1-*, 2-*, 3-*, 5-*, 7-* (with 7-notif-full.log, 7-control-notif-full.log, 7-vibrator.log, 7-control-vibrator.log), 9-stop.log, 9-list-after.log;
- instance.txt;
- dumps/ and gen/;
- my helper scripts, adapted from dt-trip-package-11.

## Questions for Arnaud

none
