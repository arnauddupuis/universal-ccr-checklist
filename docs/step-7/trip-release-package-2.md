# Device tester: release package from f6f3943 (correction round K5), built, installed on a cloud device and photographed

**Result:** I regenerated the checklist files and each one matches the checked-in file byte for byte. The release build exits 0. The permissions are the same list as the first package, and there is **no android.permission.INTERNET**. The package is signed with the same debug key as before.

On the Android 16 cloud device I took 41 pictures and looked at each one. Every letter of point 3 and point 4 is **right**. I saw no squeezed column, no value hidden in its field, and nothing drawn under the navigation bar. Two small things are worth noting (see "What still looks wrong").

I ran no test, connected to no phone, did not call the advisor and changed no file of the checkout. The instance I started is stopped. Every value I typed is invented.

- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_03fec4da-de7-1
- **HEAD:** `git rev-parse --short HEAD` gave f6f3943 (f6f39433761fcfb60a5bbfaabf3fc31d2587379b).
- **`GIT_OPTIONAL_LOCKS=0 git status --short`:** empty before, empty at the end.
- **Scratch folder:** /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-2/. It holds one log per command, `index.md`, `instance.txt`, `dumps/`, and helpers copied from dt-trip-pictures with the serial changed (ui.py, find.py, tick.py, d.sh, shot.sh, t.sh, sw.sh, tickall.sh), plus three of mine (cb.py, st.sh, tickstep.sh).

## 1. The checklist files, regenerated before the build (D70 (a))
- **Command:** `python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen`. These are the arguments of tools/check.sh:100, with the scratch folder as output.
  - Exit 0.
  - It printed "…/gen/app-texts.json: written from docs/content/app-texts.md", and the same for cell-types.json and sidewinder.json.
- **Comparison:** `cmp` of each file with the file of the same name in assets/checklists/.
  - app-texts.json: exit 0.
  - cell-types.json: exit 0.
  - sidewinder.json: exit 0.
  - No file is only in assets/checklists/.
  - The files are identical, so I went on to the build. Logs: 1-generate.log, 1-cmp.log.

## 2. The build and the package
**`flutter build apk --release`** (/home/arnaud/Local_Installs/flutter/bin/flutter): exit 0. The gradle process I saw before was an idle daemon; no other build was running. Last lines:
```
Font asset "MaterialIcons-Regular.otf" was tree-shaken, reducing it from 1645184 to 3672 bytes (99.8% reduction). ...
Running Gradle task 'assembleRelease'...                           45.6s
✓ Built build/app/outputs/flutter-apk/app-release.apk (69.3MB)
```

**The package:**
- build/app/outputs/flutter-apk/app-release.apk: 69270947 bytes.
- sha256: `599c0dad7d6644eae75177b524971b4bf421af53c26b3fa5b09528f4d72219ab`

**`aapt2 dump badging`** (build-tools 36.0.0): exit 0.
```
package: name='io.github.arnauddupuis.universalccrchecklist' versionCode='1' versionName='1.0.0' platformBuildVersionName='17' platformBuildVersionCode='37' compileSdkVersion='37' compileSdkVersionCodename='17'
minSdkVersion:'34'
targetSdkVersion:'36'
application-label:'CCR Checklist'
```

**`aapt2 dump permissions`:** exit 0. It is the same list as the first package (docs/step-7/trip-release-package.md), with **no android.permission.INTERNET** and no difference.
```
package: io.github.arnauddupuis.universalccrchecklist
uses-permission: name='android.permission.RECEIVE_BOOT_COMPLETED'
uses-permission: name='android.permission.SCHEDULE_EXACT_ALARM'
uses-permission: name='android.permission.VIBRATE'
uses-permission: name='android.permission.POST_NOTIFICATIONS'
permission: io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION
uses-permission: name='io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'
```

**`apksigner verify --print-certs`:** exit 0. It also printed the usual Java "restricted method" warnings. This is the same debug key of this machine as the first package.
```
Signer #1 certificate DN: C=US, O=Android, CN=Android Debug
Signer #1 certificate SHA-256 digest: a95198205ad999f7f152e50013bcd07cbb1efb7cbac7ed6619cf1293dfdbd6c2
```

**The copy:** /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-2/universal-ccr-checklist-trip-f6f3943.apk
- 69270947 bytes.
- sha256 `599c0dad7d6644eae75177b524971b4bf421af53c26b3fa5b09528f4d72219ab`, the same as the build.

## The device
- **Prerequisites:** `gmsaas doctor` exit 0 ("Authentication OK. Android SDK OK."). The list before the start showed only `demo-android-16 RECYCLED`, which is not ours; I did not touch it.
- **Start:** `gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb trip-dt-package-2 --max-run-duration 120` exit 0, uuid **4946beb4-eb66-413b-a211-c3aeb806c541**. The list showed it ONLINE.
- **Connect:** `gmsaas instances adbconnect` exit 0, serial `localhost:35599`, and `adb devices` showed it as "device".
- **Set-up:** `wm dismiss-keyguard` and `svc power stayon true`.
- **The device:** 570×1230 px at 220 dpi (about 414 dp wide), Android 16, font_scale 1.0.
- **Install:** `adb install` exit 0, "Success". The application was started with monkey (exit 0).

## Index of the pictures (index.md, whole)
Instance STARTED by me: 4946beb4-eb66-413b-a211-c3aeb806c541 name trip-dt-package-2. Package: universal-ccr-checklist-trip-f6f3943.apk (sha256 599c0dad7d6644eae75177b524971b4bf421af53c26b3fa5b09528f4d72219ab). Every value typed is INVENTED.

- 01-disclaimer.png: First start after install: 'Universal CCR Checklist', the disclaimer text, 'Do not show anymore', 'Accept'. Device 570x1230 px at 220 dpi (about 414 dp), font_scale 1.0. Nothing looks wrong.
- 02-cell1-filled.png: Cell 1 form filled (INVENTED): Galvanic cell, manufacture date '2026-05', installation date '2026-11-10' typed. Nothing looks wrong (the Draft banner touches 'Position 1', as before).
- 03-run-opens.png: (a) Run as it opens (started from the unit screen, Metric chosen in the first-time dialog): bar 'Predive Checklist' with Back and the three dots, counter '0 / 34', then the HEADER at the very top: 'Diver:' field, 'Date:' 2026-12-09 with a calendar button, 'Time (HH:MM)' 04:47, 'Dive Location:' / Optional, 'Planned Depth:' Value m / Optional, 'Planned Set Point:' Value bar / Optional, 'Today's Dive Number:' Value. The list stops at the top of the navigation bar (nothing drawn behind it). RIGHT (D73 (c)).
- 04-ws-air-empty-1.png: (b) Header typed (INVENTED: 'Invented Diver', 'Invented outcomes dive site', Planned Depth 30 m), steps 1-2 ticked (2 / 34). Step 4 '...fill in column 1 and 2 of Linearity Worksheet', 'Not answered', then THE WORKSHEET IN AIR, NOTHING TYPED: 'Linearity Worksheet', for each cell 'Cell n', heading 'MV', an empty field about 425 px (193 dp) wide with 'mV' on its right, 'Required' under it, then the lines '/ .21:', 'Actual:', '%:' with no value, a rule between cells. No column of single letters, nothing that reads as 0. RIGHT. (The nav bar is black with a 'hide keyboard' arrow because a header field kept the focus; this device draws no on-screen keyboard.)
- 05-ws-air-empty-2.png: (b) Rest of the empty worksheet in air: cell 3's 'Required', '/ .21:', 'Actual:', '%:' (no values), then two full-width blue Info boxes ('The linearity worksheet assumes a correct calibration of the O2 sensors.'; 'This result is the linearity of the cell up to 1.0 bar at the surface. ... current limiting cannot be checked before the dive.'), the line 'Range of the KISS manual in air: 9 to 13 mV', then step 5 with its 'Value %' field. RIGHT. (No line about the '/ .21' column is drawn here while nothing is typed.)
- 06-ws-air-typing-cell1.png: (b) While the first reading is typed (INVENTED fixture 10.3, sidewinder.C1 cell 1): cell 1's field focused, '10.3' with the cursor and 'mV' on the right, whole and readable; 'Required' still under it; '/ .21: —' now drawn for cell 1; cells 2 and 3 empty; at the bottom a grey box with a question mark 'This version of the application does not show the values of column / .21 yet.' (no question code). RIGHT. Small (known, after the trip): 'Required' stays under a field that holds a value.
- 07-step5-value-unit.png: (c) A step with a value and its unit: step 5 'Analyse O2 cylinder: 98.7% O2' (INVENTED fixture V8 98.7 typed in the field 'Value' with unit '%', focused; the step text fills its blank), 'Not answered' (not ticked yet), 'Required' under the field. Above it: the end of the worksheet in air (end of an Info box of cell 3 'cannot be shown.'), the grey box 'This version of the application does not show the values of column / .21 yet.', the two blue Infos, 'Range of the KISS manual in air: 9 to 13 mV'. RIGHT. (The list moved down by about 140 px while I typed, because the worksheet's Info boxes appeared once the focus left cell 3: my first tap on step 5's box missed.)
- 08-ws-air-typed-1.png: (b) Worksheet in air, the three readings typed (INVENTED fixtures 10.3, 10.6, 10.9), the focus elsewhere (in step 5's field), first screenful: 'Cell 1' MV field '10.3 mV', 'Required', '/ .21: —', 'Actual:', '%:'; 'Cell 2' '10.6 mV', same lines, then cell 2's blue box at full width 'Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.' (three lines); 'Cell 3' '10.9 mV'. Each value visible in its field. RIGHT. Small: 'Required' under fields that hold a value; 'Actual:' and '%:' carry nothing in air (empty, not 0).
- 09-ws-air-typed-2.png: (b) Second screenful of the typed worksheet in air: end of cell 2's Info, 'Cell 3' '10.9 mV', 'Required', '/ .21: —', 'Actual:', '%:', cell 3's Info at full width; then the grey box 'This version of the application does not show the values of column / .21 yet.', the two blue Infos, 'Range of the KISS manual in air: 9 to 13 mV' at the bottom edge, above the nav bar. The whole worksheet in air fits in under two screenfuls. RIGHT.
- 10-ws-air-warning.png: (b) THE WARNING: cell 1's reading in air changed to 13.9 mV (INVENTED; the line under the worksheet prints 'Range of the KISS manual in air: 9 to 13 mV', 13.9 is above it), the focus moved to cell 2's field: under cell 1 a red box AT FULL WIDTH 'Critical warning: Above 13 mV.' on one line; cell 2's field focused '10.6' with the cursor; cell 2's Info box is not drawn while its field has the focus (as the round intends: the boxes of the focused cell wait for the focus to leave); cell 3 '10.9 mV'. RIGHT.
- 11-step7-failed-optional.png: (c) OPTIONAL step 7 marked Failed through its row's menu (bottom sheet 'Step 7' / 'Failed' / 'Skipped / not applicable'), its value left empty: round black cross, 'Failed (optional step)', the empty 'Value' field, under it 'Required only when the step is ticked.', then the orange 'Warning: This step failed.'. Above: step 6 ticked, 'Passed', its field 'Invented diluent 19/41' (INVENTED fixture V9, focused), the text fills its blank. Counter 5 / 34. RIGHT (D73 (d)).
- 12-step8-skipped.png: Optional step 8 marked 'Skipped / not applicable (optional step)' through its menu: circled minus, its empty 'Value' field. Step 7 above unchanged ('Required only when the step is ticked.', orange warning). TO NOTE: when the bottom sheet closed, the list jumped back up by about 400 px to bring step 6's field into view (it still had the focus, as the cloud device has no keyboard to close): the diver touching the menu of a row lower down sees the list move after the sheet. Not a value fault; same family as D73 (b).
- 13-timer-before-start.png: (d) Timed step 26 'Perform negative check on air (should hold .18/.19)' before its start: 'Not answered', 'Duration: 60 s, maximum.', black pill 'Start timer', grey box 'The phone will not sound, vibrate or alert at the end of a timer, also when it is locked or the application is in the background: notifications are not allowed.' with 'Allow notifications', then '(Longer is not necessary and will damage the diaphragm.)'. Counter 21 / 34. RIGHT.
- 14-timer-running.png: (d) Step 26 running, about 5 s in: 'Duration: 60 s, maximum.', '0:55 left' in large figures, a progress bar, a black round 'Stop' button; the grey box about notifications stays. Readable. RIGHT.
- 15-ws-oxygen-typed-1.png: (e) Worksheet in oxygen (step 30, 'Not answered' yet), the three readings typed (INVENTED fixtures 47.2, 48.4, 49.6; focus in the free notes at the end of the list), first screenful: 'Cell 1' heading 'Actual', field '47.2 mV', 'Required', then 'MV: 13.9 mV', '/ .21: —', '%: 71.30%', two red boxes at full width 'Critical warning: Above 13 mV.' and 'Critical warning: Below 75 %.'; 'Cell 2' 'Actual' '48.4 mV', 'MV: 10.6 mV', '/ .21: —', '%: 95.88%', then its blue Info at full width. Each value visible. RIGHT. Small (known): '%: 71.30%' repeats the '%'; 'Required' under a field that holds a value. The low linearity of cell 1 comes from the invented 13.9 mV in air.
- 16-ws-oxygen-typed-2.png: (e) Oxygen worksheet, second screenful: end of cell 2 ('%: 95.88%', Info), 'Cell 3' 'Actual' '49.6 mV', 'Required', 'MV: 10.9 mV', '/ .21: —', '%: 95.55%', its Info at full width; then the lines under the worksheet: grey box 'This version of the application does not show the values of column / .21 yet.' (NO question code), the blue 'The linearity worksheet assumes a correct calibration of the O2 sensors.', the start of the blue Info on the 1.0 bar linearity. RIGHT (D73 (e)).
- 17-ws-oxygen-typed-3.png: (e) Under the oxygen worksheet: the grey '/ .21' box (no question code), the two blue Infos, the line 'Good sensors should be in the range of 35‐ 60 mV at sea level in 100% oxygen.' (no box), then step 31 (ticked, 'Passed', timer not run) 'Duration: 3 min, minimum.', 'This is the default duration.', 'Start timer'. RIGHT.
- 18-run-end.png: (f) End of the list (32 / 34; step 3 left unanswered on purpose, optional step 34 left unanswered): end of step 34's grey notifications box, reminders 35 and 36 (megaphone icon), 'The diluent tank is NOT an adequate gas supply for emergency situations.', the 'Free notes' field focused with the INVENTED note 'Invented note: package two pictures, no diver took these readings.', then the big button: a black rectangle with rounded corners, its three lines of white text 'Are you certain that you correctly checked everything (need I remind you that your life depends on it)?' well inside its shape, WHOLE above the navigation bar (button y 955-1120, bar starts at 1164). RIGHT (D72 (d), (e)).
- 19-final-blocked-top.png: (g) Big button touched with the free notes field focused: 'Final confirmation', top: 'Predive Checklist', 'Unit: Invented Package Two Unit', red 'Critical warning: This checklist has a critical warning.', 'What stops the completion' with ONE card 'Step 3: Check age of sensors / Not answered: this step is not optional.' and a chevron; 'Warnings that will be recorded': 'Step 4: ...' with 'Cell 1: Critical warning: Above 13 mV.' and the Infos of cells 2 and 3, all full width; start of 'Step 7: ...'. RIGHT.
- 20-final-blocked-2.png: (g) Final confirmation, middle: 'Step 7: ...' with orange 'Warning: This step failed.'; 'Step 30: ...' with red 'Cell 1: Critical warning: Below 75 %.'; 'Failed steps': Step 7; 'Skipped steps': the new line 'The optional steps left unanswered will be listed here once nothing stops the completion.' then 'Step 8: ...' (no 'None.'); 'Once completed, it can no longer be changed.'; 'The checklist cannot be completed until these are answered.'. RIGHT (D73 (f)).
- 21-final-blocked-end.png: (g) Final confirmation, end: '... Skipped steps' (new line, step 8), 'Once completed, it can no longer be changed.', 'The checklist cannot be completed until these are answered.', the black 'Aborted / Do not dive' button (the only action) whole above the navigation bar (y 1032-1120, bar at 1164); the list ends there. RIGHT (D72 (d)).
- 22-card-back-at-step3-1s.png: (g) 1 s after touching the card 'Step 3' (the free notes field had the focus before the big button): the run screen comes back with STEP 3 'Check age of sensors' at the TOP of the screen (its box at y 176-264, just under the counter '32 / 34'), 'Not answered', with its cell ages and Infos, then step 4 (Passed) and the start of the worksheet ('Cell 1' '13.9 mV'). The navigation bar is white again (no 'hide keyboard' arrow): the focus was released. RIGHT (D73 (b)).
- 23-card-back-at-step3-3s.png: (g) Same, 3 s after the touch: unchanged, step 3 still at the top of the screen; the list did not move back to the free notes. RIGHT (D73 (b)).
- 24-run-end-again.png: (h) Step 3 ticked (33 / 34; only optional step 34 unanswered), the end of the list again: free note kept, nothing focused (nav bar white), the big button whole above the navigation bar. RIGHT.
- 25-final-ok-top.png: (h) Final confirmation with nothing that stops it: no 'What stops the completion' section; red 'Critical warning: This checklist has a critical warning.', 'Warnings that will be recorded': Step 4 (cell 1 'Above 13 mV.', Infos of cells 2 and 3), Step 7 'Warning: This step failed.', start of Step 30. RIGHT.
- 26-final-ok-end.png: (h) End of the confirmation with nothing that stops it: Step 30 'Cell 1: Critical warning: Below 75 %.'; 'Failed steps': Step 7; 'Skipped steps': the old sentence 'An optional step left unanswered is recorded as skipped.', Step 8 AND Step 34 'Pre‐breathe the KISS rebreather for at least 5 minutes before entering the water'; 'Once completed, it can no longer be changed.'; black 'Aborted / Do not dive' and the outlined second-touch button repeating 'Are you certain that you correctly checked everything (need I remind you that your life depends on it)?', both whole above the navigation bar (y 955-1120, bar at 1164). RIGHT (D73 (f), D72 (d)).
- 27-after-completion.png: (h) After the second touch: 'Checklist completed', 'Always perform a bubble check.', 'Always know your PO2!' in large text, black 'Done'. RIGHT.
- 28-history-list.png: (i) 'Done' led to the unit's screen; 'Past checklists': Draft banner, one entry '2026-12-09 04:47 / Predive Checklist / Completed' with a red 'Critical warning: recorded on this checklist.' and a chevron. RIGHT.
- 29-record-1.png: (i) The record, head: check icon 'Completed', 'Unit: Invented Package Two Unit', Draft banner, 'Diver: Invented Diver', 'Date: 2026-12-09 04:47', 'Dive Location: Invented outcomes dive site', 'Planned Depth:' / 'Value: 30 m', 'Planned Set Point:' / 'Value: nothing entered', 'Today's Dive Number:' / 'Value: nothing entered', 'Dive Buddy: nothing entered', steps 1 and 2 Passed (read-only boxes). RIGHT.
- 30-record-2.png: (i) Record: steps 2, 3 (with the cell ages and the note 'These installation dates and ages are computed from the cells as they are recorded today: they are not stored with this checklist.'), step 4 Passed and its worksheet: 'Linearity Worksheet', 'Cell 1', 'MV: 13.9 mV', '/ .21: —', 'Actual: 47.2 mV', '%: 71.30%', then the red 'Critical warning: Above 13 mV.' at full width. Each typed reading is a value with its unit. RIGHT.
- 31-record-3.png: (i) Record, first worksheet continued: the two red warnings of cell 1 ('Above 13 mV.', 'Below 75 %.') at full width; 'Cell 2' 'MV: 10.6 mV', '/ .21: —', 'Actual: 48.4 mV', '%: 95.88%', its Info; 'Cell 3' 'MV: 10.9 mV', '/ .21: —', 'Actual: 49.6 mV', '%: 95.55%', its Info; the grey 'This version of the application does not show the values of column / .21 yet.'; start of the blue Info. The whole first worksheet of the record takes about one and a half screenfuls. RIGHT. Note: the record's worksheet at step 4 already shows the Actual and % columns typed at step 30 (the same worksheet drawn twice, as in the run).
- 32-record-4.png: (i) Record after the first worksheet: the two blue Infos, 'Range of the KISS manual in air: 9 to 13 mV', step 5 'Analyse O2 cylinder: 98.7% O2' Passed 'Value: 98.7 %', step 6 'Value: Invented diluent 19/41', step 7 (Failed, optional step) starting. RIGHT.
- 33-record-ws2-1.png: (i) Record, step 30 Passed and its worksheet: 'Cell 1' 'MV: 13.9 mV', '/ .21: —', 'Actual: 47.2 mV', '%: 71.30%', red 'Critical warning: Above 13 mV.' and 'Critical warning: Below 75 %.' at full width; 'Cell 2' 10.6 mV / — / 48.4 mV / 95.88% and its Info; 'Cell 3' 'MV: 10.9 mV'. RIGHT.
- 34-record-ws2-2.png: (i) Record, end of the second worksheet: 'Cell 3' 'MV: 10.9 mV', '/ .21: —', 'Actual: 49.6 mV', '%: 95.55%', its Info; the grey 'This version of the application does not show the values of column / .21 yet.' (no question code), the two blue Infos, 'Good sensors should be in the range of 35‐ 60 mV at sea level in 100% oxygen.'. RIGHT.
- 35-record-end.png: (i) Record, end (cannot scroll further): step 33 Passed, step 34 'Skipped / not applicable (optional step)', 'As printed: for at least 5 minutes', 'Duration: 5 min, minimum.', 'The timer was not run.'; reminders 35, 36; the diluent line; 'Free notes: Invented note: package two pictures, no diver took these readings.' WHOLE above the navigation bar (ends y 1120, bar at 1164). RIGHT (D72 (d); the earlier package drew this last line under the bar).
- 36-200-run-top.png: (4) AT 200% (font_scale 2.0, read back 2.0): a new run started from the unit screen opens at its very top: bar 'Predive Checklist' (one line), '0 / 34', 'Diver:', 'Date:' 2026-12-09 with the calendar button, 'Time (HH:MM)' 05:07, 'Dive Location:' / Optional, 'Planned Depth:' Value m / Optional, 'Planned Set Point:'. Text doubled and whole; the list stops at the navigation bar. RIGHT. Small: the 'Time (HH:MM)' label touches the date's underline above it.
- 37-200-ws-typing.png: (4) 200%: step 4's worksheet in air, 10.3 being typed in cell 1 (INVENTED fixture): 'Cell 1' beside the heading 'MV' and a focused field about 175 dp wide showing '10.3' and 'mV' whole; 'Required'; '/ .21: —', 'Actual:', '%:'; 'Cell 2' empty field 'mV', 'Required', '/ .21:', 'Actual:', '%:'. At this width (414 dp) the field stays beside the cell name at 200%. RIGHT.
- 38-200-ws-focus-next.png: (4) 200%: focus moved to cell 2's field (cursor in it): cell 1 now unfocused shows '10.3' and 'mV' whole in its field, 'Required', '/ .21: —' (cell 1 has a manufacture date, so no Info box under it); cell 2 focused, empty. RIGHT.
- 39-200-run-end.png: (4) 200%: end of the list: end of reminder 36, the diluent line, the empty 'Free notes' field, the big button: a black rectangle with rounded corners, its five lines of white text 'Are you certain that you correctly checked everything (need I remind you that your life depends on it)?' all inside the shape with margin, WHOLE above the navigation bar (y 798-1120, bar at 1164). RIGHT (D72 (e)).
- 40-200-cancel-dialog.png: (4) 200%: menu of the bar ('Abort / Do not dive', 'Cancel the checklist') then the dialog 'Cancel this checklist?', 'It is deleted and is not recorded.', black 'Cancel the checklist', outlined 'Back to the checklist'; text wraps inside the buttons. RIGHT. TO NOTE: behind the dialog the list has jumped from the end of the list back up to the worksheet (cell 2's field, still focused, brought itself into view when the menu opened): the same jump as picture 12.
- 41-200-after-cancel.png: (4) 200%: after 'Cancel the checklist': the HOME screen ('CCR Checklist', 'Your units', the unit's card with 'Default unit', the Draft banner and the Infos of cells 2 and 3), no message. Text wraps whole. RIGHT.
- (no picture): font_scale put back to 1.0 and read back: 1.0.
STOPPED 4946beb4-eb66-413b-a211-c3aeb806c541 (stop exit 0); list shows only demo-android-16 RECYCLED (not ours).

## Point 3 and point 4, letter by letter
The invented values I typed:
- **Unit:** "Invented Package Two Unit".
- **Cells:** three galvanic cells installed 2026-11-10. Cell 1 has a manufacture date of 2026-05; cells 2 and 3 have none.
- **Header:** "Invented Diver", "Invented outcomes dive site", 30 m.
- **Fixtures of integration_test/outcomes_test.dart:** C1 = 10.3 / 10.6 / 10.9; C3 = 47.2 / 48.4 / 49.6; V8 = 98.7; V9 = "Invented diluent 19/41"; V17 = 6.5; V18 = 207; V19 = 193.
- **Out of range on purpose:** cell 1 in air changed to 13.9. The note under the row prints "Range of the KISS manual in air: 9 to 13 mV".

The letters:
- **(a) Right** (picture 03). The run opens at its very top: "Diver:", "Date:" 2026-12-09, "Time (HH:MM)" 04:47, "Dive Location:", "Planned Depth:", "Planned Set Point:", "Today's Dive Number:".
- **(b) Right** (pictures 04–06, 08–10).
  - **Nothing typed:** each cell shows "Cell n", "MV", an empty field with "mV", "Required", and the lines "/ .21:", "Actual:", "%:" with no value.
  - **While typing:** "10.3" is whole in a focused field, next to "mV".
  - **Three readings typed, focus elsewhere:** "10.3 mV", "10.6 mV" and "10.9 mV" are visible in their fields. The Infos are at full width, and the worksheet takes under two screenfuls.
  - **The warning:** "Critical warning: Above 13 mV." is red, at full width, on one line.
- **(c) Right** (07, 11).
  - Step 5 shows "Analyse O2 cylinder: 98.7% O2" with "98.7" and "%" in its field.
  - Optional step 7, marked Failed, shows "Failed (optional step)", its empty field, "Required only when the step is ticked." and "Warning: This step failed.".
- **(d) Right** (13, 14).
  - Before the start: "Duration: 60 s, maximum.", "Start timer", and the grey notifications box.
  - While it runs: "0:55 left", a bar and "Stop".
- **(e) Right** (15–17).
  - Linearity: cell 1 "%: 71.30%" with "Critical warning: Below 75 %.", cell 2 "95.88%", cell 3 "95.55%".
  - The line under the worksheet reads "This version of the application does not show the values of column / .21 yet.", with **no question code**.
- **(f) Right** (18). The big button is a rounded rectangle, its three lines of text inside it, whole above the navigation bar.
- **(g) Right** (19–23).
  - **Top:** "What stops the completion" holds one card, "Step 3: Check age of sensors / Not answered: this step is not optional.".
  - **Skipped steps:** the new line "The optional steps left unanswered will be listed here once nothing stops the completion." then Step 8, with no "None.".
  - **End:** "Aborted / Do not dive" is whole above the bar.
  - **The card:** I touched it while the free notes field had the focus. The run came back with **step 3 at the top of the screen**: its box sits just under the counter "32 / 34". It was still there 3 s later, and the focus was released.
- **(h) Right** (24–27).
  - The confirmation no longer has the "What stops the completion" section.
  - The skipped steps show the old sentence "An optional step left unanswered is recorded as skipped." with steps 8 and 34.
  - The second touch led to "Checklist completed", "Always perform a bubble check.", "Always know your PO2!" and "Done".
- **(i) Right** (28–35).
  - **Past checklists:** one entry, "2026-12-09 04:47 / Predive Checklist / Completed", with its red box.
  - **The record:** each reading is shown as a value with its unit ("MV: 13.9 mV", "Actual: 47.2 mV", "%: 71.30%"), and the warnings are at full width in both worksheets.
  - **Its end:** "Free notes: Invented note: …" is whole above the bar.
- **(4) Right** (36–41).
  - **Settings:** font_scale 2.0 was set and read back as 2.0; at the end 1.0 was set and read back as 1.0.
  - **The new run:** it opens at its top.
  - **The worksheet:** "10.3 mV" is whole while typed and after the focus moved to cell 2. At 414 dp the field stays beside the cell name.
  - **The big button:** five lines, all inside its shape, above the bar.
  - **Cancel:** I cancelled from the menu of the bar ("Cancel this checklist?", "It is deleted and is not recorded."), and it landed on the home screen.

## WHAT STILL LOOKS WRONG, IN THE ORDER A DIVER WOULD MIND
1. **The list jumps when a field keeps the focus** (pictures 12 and 40). Two cases:
   - When a bottom sheet (the menu of a row) or the menu of the bar closes or opens, the list scrolls back to the field that still has the focus, about 400 px up or more.
   - At step 4 → 5 the list also shifted by about 140 px while typing: the Infos of the cell that loses the focus appear above.

   The D73 (b) fix covers the confirmation card only. Nothing typed is lost. On a phone, closing the keyboard may release the focus; I could not check this here.
2. **Cosmetic, already known:**
   - "Required" stays under a field that holds a value.
   - "%: 71.30%" repeats the "%".
   - At 200% the "Time (HH:MM)" label touches the underline of the date above it.
3. **To note, not a layout fault:** this package still shows "Draft, not validated: do not use it for a dive" on the Sidewinder unit, the checklist, the history and the record.

## What I could not do, and why
- **No soft keyboard.** This cloud device draws no on-screen keyboard: it has a hardware keyboard, and the navigation bar only shows a "hide keyboard" arrow. I typed with `adb input text`. So I could not check whether the keyboard hides the field being typed, nor the D73 (b) case with the keyboard up.
- **Not done:** the rotation check and the TalkBack check from the reviewer's list were not asked of me.
- **My own helper:** its taps missed steps 17 and 18 at first, because the list was moving. I found them with a scan and ticked them by hand.
- **Not run:** the "Allow notifications" and exact-alarm flows, and the full 60 s timer end. I waited 58 s and saw "Time reached: 1:00.", but took no picture of it.

## The instance
- `gmsaas instances stop 4946beb4-eb66-413b-a211-c3aeb806c541`: exit 0.
- `gmsaas instances list` after the stop:
```
UUID                                  NAME             ADB SERIAL    STATE
------------------------------------  ---------------  ------------  --------
d2e32707-e1b8-4ed2-9606-9593fe0f6a9c  demo-android-16  0.0.0.0       RECYCLED
```
- trip-dt-package-2 is no longer listed. demo-android-16 is not ours; I did not touch it.

## The checkout at the end
- **`GIT_OPTIONAL_LOCKS=0 git status --short`:** empty. HEAD is still f6f39433761fcfb60a5bbfaabf3fc31d2587379b.
- **Written by the build, all ignored:** build/, .dart_tool/, and the android/ local files (android/.gradle/, local.properties, gradlew and others).
- **Under /tmp:** I wrote only to the scratch folder.

## Questions for Arnaud
None.
