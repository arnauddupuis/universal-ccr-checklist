# Device test of the trip package 10 (commit 2d47cce: tasks E and F merged)

## Results to read first
- **Android accepted the install over his package.** `adb install -r` of the new package over f996ac3 answered "Performing Streamed Install / Success". Everything was kept:
  - the unit and its three cells;
  - run B, still in progress, with its location "Invented Reef Ten B" and its reading 10.3;
  - the history, with run A ("Aborted / Do not dive");
  - POST_NOTIFICATIONS (granted=true, USER_SET) and SCHEDULE_EXACT_ALARM (allow).
- **The old record opens.** Run A was closed in the old package. In the new one, at step 14 it reads "Value: nothing entered". The note "This value cannot be entered…" is gone. No line about a fingerprint or its check appears anywhere in a record, in either package: a search of every dump of the records found none. The reviewer expected the record to say the check matches. That line does not exist on this screen.
- **Nothing of task E shows on a Sidewinder.** I compared the screens text by text and position by position (the dumps), between the old and the new package in the same state. They are identical for:
  - the unit screen with a run in progress (pictures 12 and 22);
  - the unit screen with no run (pictures 09, 47 and 55);
  - the end of the unit screen (pictures 24 and 56).

  The home screen (picture 20) matches pictures-f996ac3/14 line for line. The screen after the completion (picture 46) reads "Checklist completed / Always perform a bubble check. / Always know your PO2! / Done", the same as pictures-f6c707e/77. It has no reminder and no timer.
- **Row R22 is step 14 on the screen, and it works as described.**
  - It shows two fields side by side, "h" and "min", and "Optional".
  - 1 and 30 give "…before this dive: 1 h 30 min". Both values survive a kill.
  - 75 in the minutes gives "The minutes go from 0 to 59." once no field has the focus. The sentence goes back to "____" and "Optional" comes back. The fields still show 1 and 75 after a kill.
  - 1 and 5 give "1 h 5 min". Two empty fields give "____" and "Optional". 2 alone in the hours gives "2 h 0 min".
  - At 200% the two fields stack, whole.
  - The completed record shows "Value: 1 h 30 min" and has no field that can be typed.
- **The timer still alerts.** A notification was posted 61 s after the start of step 26 ("End of a timer / Step 26: 60 s reached.", importance=4, channel timer-end, category alarm).
- **Android also accepts the older package over the new one** ("Success": every package says versionCode 1). The older package starts and keeps the history. It shows the completed record's step 14 as "Note surface interval before this dive: 90", a bare number of minutes, with its old note "This value cannot be entered…". This is what D91 (e) foresees. Reinstalling the new package brings back "1 h 30 min".
- I stopped the instance and checked the stop. No file of the checkout changed.

## Checkout
- Path: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d
- `GIT_OPTIONAL_LOCKS=0 git rev-parse --short HEAD`: 2d47cce, before and after. Full hash: 2d47cce0415d1819b7842b53f8a5e942832745d8.
- `git status --short`: empty before and empty at the end.
- The build wrote only to paths git ignores (build/, .dart_tool/, android/…).
- The main checkout: I only read build/trip/universal-ccr-checklist-trip-f996ac3.apk there. Its `git status --short` is empty.

## 1. Checklist files generated again (D70 (a))
- `python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen` exited 0. It wrote app-texts.json, cell-types.json and sidewinder.json.
- `cmp` against assets/checklists/ gave "same" with exit 0 for all three.
- Logs: 1-generate.log and 1-cmp.log.

## 2. The build
- `/home/arnaud/Local_Installs/flutter/bin/flutter build apk --release` exited 0. Its last lines:
  ```
  Running Gradle task 'assembleRelease'...                           36.9s
  ✓ Built build/app/outputs/flutter-apk/app-release.apk (70.0MB)
  ```
- build/app/outputs/flutter-apk/app-release.apk: 70027267 bytes, sha256 `26b0140a16e58a5cd5fdb5e4c0c067641b2018b5c320c57151cd80befdc8416a`.
- **The copy:** /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-10/universal-ccr-checklist-trip-2d47cce.apk. It is 70027267 bytes, sha256 `26b0140a16e58a5cd5fdb5e4c0c067641b2018b5c320c57151cd80befdc8416a`, the same as the build.
- **`aapt2 dump badging`** (build-tools 36.0.0), exit 0:
  - `package: name='io.github.arnauddupuis.universalccrchecklist' versionCode='1' versionName='1.0.0'`
  - `minSdkVersion:'34'`, `targetSdkVersion:'36'`
  - `application-label:'CCR Checklist'`
- **`aapt2 dump permissions`**, exit 0. A `diff` against the log of package 9 is empty (exit 0). `grep -c INTERNET` gives 0. **There is no difference and no INTERNET.**
  ```
  package: io.github.arnauddupuis.universalccrchecklist
  uses-permission: name='android.permission.RECEIVE_BOOT_COMPLETED'
  uses-permission: name='android.permission.SCHEDULE_EXACT_ALARM'
  uses-permission: name='android.permission.VIBRATE'
  uses-permission: name='android.permission.POST_NOTIFICATIONS'
  permission: io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION
  uses-permission: name='io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'
  ```
- **`apksigner verify --print-certs`**, exit 0. Apart from Java "restricted method" warnings, it printed:
  - `Signer #1 certificate DN: C=US, O=Android, CN=Android Debug`
  - `Signer #1 certificate SHA-256 digest: a95198205ad999f7f152e50013bcd07cbb1efb7cbac7ed6619cf1293dfdbd6c2`

  That digest is the same as in trip-release-package-9.md.

## The device
- `gmsaas doctor` exited 0: "Authentication OK. Android SDK OK."
- The list before the start showed only `d2e32707-… demo-android-16 0.0.0.0 RECYCLED`. It is not ours and I did not touch it.
- `gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb trip-dt-package-10 --max-run-duration 120` exited 0.
  - It gave `b6fd5f37-00db-4e6d-b4c1-1e40f00bcdcb`.
  - `instances get` showed it ONLINE.
- `adbconnect` exited 0 and gave localhost:40165. `adb devices` showed `localhost:40165 device`.
- The device: Android 16, 570x1230 px at 220 dpi.
- I ran `wm dismiss-keyguard` and `svc power stayon true`.
- The instance id and its times are noted in instance.txt in the scratch folder.

## Index of the pictures (index.md, whole)
Folder: /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-10. Every value typed is INVENTED.

- 01-old-disclaimer.png: OLD package f996ac3, fresh install, font_scale 1.0: 'Universal CCR Checklist', 'The application does not replace the manufacturer's procedures or proper rebreather training.', 'Do not show anymore' (not ticked), 'Accept'. Right.
- 02-add-unit.png: OLD package: 'Add a unit', 'Sidewinder' chosen, Draft notice, 'Name' 'Invented Package Ten Unit' (INVENTED), '3 cells', 'Create the unit'. Right.
- 03-old-cell1-filled.png: OLD package: 'New cell', 'Unit: Invented Package Ten Unit', 'Position 1', 'Galvanic cell' chosen, 'Manufacture date, optional' EMPTY, 'Installation date, optional' '2026-11-18' (INVENTED). Saved; cells 2 and 3 entered the same way. Right.
- 04-old-unit-three-cells.png: OLD package: the unit scrolled to its cells: 'Cell 1 · Galvanic cell', 'Manufacture date not entered', 'Installed 2026-11-18' (INVENTED), blue 'Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.', 'Change the cell'; the same for cells 2 and 3; 'Correct the unit'. (After cell 1 was saved, the unit showed its notice about notifications; a blind tap of mine hit its 'Allow notifications' and Android's dialog was answered 'ALLOW': POST_NOTIFICATIONS granted=true, USER_SET.) Right.
- 05-old-runA-top.png: OLD package: 'Start Predive Checklist on Invented Package Ten Unit', dialog 'Metric or Imperial' answered 'Metric': run A, '0 / 34', 'Diver:', 'Date:' 2026-12-10, 'Time (HH:MM)' 05:51, 'Dive Location:' empty 'Optional', 'Planned Depth:' 'Value m' 'Optional', 'Planned Set Point:' 'Value bar' 'Optional', 'Today's Dive Number:'. Right.
- 06-old-runA-air-three.png: OLD package, run A: location 'Invented Reef Ten A' typed in the header (INVENTED); step 4 worksheet in air: Cell 1 '10.3' (above, in the dump), Cell 2 '10.6 mV', Cell 3 '10.9 mV' with the focus (INVENTED, the fixtures of integration_test/outcomes_test.dart); '/ .21: —', 'Actual:', '%:', the blue Info under each cell. Right.
- 07-old-runA-R22-cannot.png: OLD package, run A: step 14 (row R22) '14. Note surface interval before this dive: ____', 'Not answered (optional step)', 'Value', with the question-mark icon: 'This value cannot be entered in this version of the application: the free notes can hold it.' Then step 15 'Note CNS before this dive: ____' with its field 'Value %' 'Optional', step 16 'Note weight used: ____' 'Value kg' 'Required'. Right (old package).
- 08-old-runA-abort-dialog.png: OLD package, run A: the menu of the bar ('Abort / Do not dive', 'Cancel the checklist'), 'Abort / Do not dive' chosen: dialog 'Abort this checklist?', 'It is recorded as "Aborted / Do not dive" and can no longer be changed.', 'Reason (optional)' 'Invented reason for the test' (INVENTED), 'Abort / Do not dive', 'Back to the checklist'. Right.
- 09-old-after-abort.png: OLD package: after 'Abort / Do not dive': back on the unit, the message 'The checklist is aborted and is kept in the past checklists.'; 'Start Predive Checklist', 'Past checklists', the cells. Right.
- 10-old-runB-reading.png: OLD package, run B (new run, location 'Invented Reef Ten B', INVENTED): step 4 'Not answered', Linearity Worksheet, Cell 1 '10.3 mV' with the focus (INVENTED); Cell 2 empty 'Required'. Right.
- 11-old-runB-step26-will-alert.png: OLD package, run B, after 'appops set ... SCHEDULE_EXACT_ALARM allow' (read back 'SCHEDULE_EXACT_ALARM: allow'), home key and back through the launcher: step 26 '26. Perform negative check on air (should hold .18/.19)', 'Not answered', 'Duration: 60 s, maximum.', 'Start timer', 'The phone will alert at the end of a timer, also when it is locked or the application is in the background.', '(Longer is not necessary and will damage the diaphragm.)'. Right.
- 12-old-unit-in-progress.png: OLD package: the unit with run B in progress: grey note 'A checklist is in progress on this unit. Until it is completed, aborted or cancelled, its cells, its number of cells and its options cannot be changed, and the unit cannot be archived or deleted.', 'Checklists', 'A checklist is in progress on this unit: Predive Checklist, 2026-12-10.', 'Continue the checklist', 'Past checklists', 'Cells', cell 1. (The hardware back key did not leave the run; the arrow of the bar did.) Right.
- 13-old-history.png: OLD package: 'Past checklists': Draft notice; '2026-12-10 05:54 / Predive Checklist / In progress' (run B); '2026-12-10 05:51 / Predive Checklist / Aborted / Do not dive / 3 warnings recorded' (run A). Right.
- 14-old-recA-top.png: OLD package: record of run A, top: 'Aborted / Do not dive', 'Reason given for the abort: Invented reason for the test', 'Unit: Invented Package Ten Unit', Draft notice, 'Diver: nothing entered', 'Date: 2026-12-10 05:51', 'Dive Location: Invented Reef Ten A', 'Planned Depth:' 'Value: nothing entered', 'Planned Set Point:' 'Value: nothing entered', 'Today's Dive Number:' 'Value: nothing entered', 'Dive Buddy: nothing entered', step 1. Right.
- 15-old-recA-R22.png: OLD package: record of run A at step 14: '14. Note surface interval before this dive: ____', 'Not answered (optional step)', 'Value', question-mark icon, 'This value cannot be entered in this version of the application: the free notes can hold it.'; step 15 'Value: nothing entered', step 16 'Value: nothing entered'. Right (old package).
- 16-old-recA-end.png: OLD package: end of the record of run A: step 33, step 34 'As printed: for at least 5 minutes', 'Duration: 5 min, minimum.', 'The timer was not run.', '35. Reminder: ...', '36. Reminder: ...', 'The diluent tank is NOT an adequate gas supply for emergency situations.', 'Free notes: nothing entered'. No line about a fingerprint or a check. Right.
- 17-new-first-screen.png: NEW package 2d47cce installed over (adb install -r: 'Success'), first start: the disclaimer again ('Do not show anymore' was never ticked), 'Accept'. Right.
- 18-new-after-accept.png: NEW package, after 'Accept': the application opens run B by itself at step 4: '0 / 34', '4. Turn on computer, note millivolts and fill in column 1 and 2 of Linearity Worksheet', 'Not answered', Cell 1 '10.3 mV' KEPT (INVENTED), Cell 2 empty 'Required'. Right.
- 19-new-runB-top.png: NEW package: top of run B kept: '0 / 34', 'Diver:' empty, 'Date:' 2026-12-10, 'Time (HH:MM)' 05:54, 'Dive Location:' 'Invented Reef Ten B' (INVENTED), 'Planned Depth:' 'Value m' 'Optional', 'Planned Set Point:' 'Value bar' 'Optional', 'Today's Dive Number:'. Right.
- 20-new-home-in-progress.png: NEW package: the home screen: 'Checklist in progress: Predive Checklist, Invented Package Ten Unit, 2026-12-10', 'Continue the checklist', 'Your units', unit card 'Invented Package Ten Unit', 'Sidewinder', 'Default unit', Draft banner, 'Cell 1 · Galvanic cell' and cells 2, 3 each with the blue Info. The same layout, line for line and at the same places, as docs/step-7/trip-device-run/pictures-f996ac3/14-new-home-in-progress.png (only the invented unit name differs). Right.
- 21-new-home-end.png: NEW package: end of the home: the unit card's three cells, 'Add a unit', 'Checklists of the application', 'Sidewinder', Draft notice, 'Predive Checklist / Checklist' with its arrow. Only the one Predive Checklist is listed under 'Checklists of the application'; nothing about a reminder list. Right.
- 22-new-unit-top.png: NEW package: the unit, top: 'Invented Package Ten Unit', 'Sidewinder', '3 cells', Draft notice, grey note 'A checklist is in progress on this unit. Until it is completed, aborted or cancelled, its cells, its number of cells and its options cannot be changed, and the unit cannot be archived or deleted.', 'Checklists', 'A checklist is in progress on this unit: Predive Checklist, 2026-12-10.', 'Continue the checklist', 'Past checklists', 'Cells', cell 1. The dump is IDENTICAL, text and bounds, to that of picture 12 (the OLD package, same state): no new heading, row or button. Right.
- 23-new-unit-middle.png: NEW package: the unit scrolled: cell 1's Info and 'Change the cell', 'Cell 2 · Galvanic cell / Manufacture date not entered / Installed 2026-11-18', Info, 'Change the cell', the same for cell 3, 'Correct the unit', 'Archive the unit'. No heading or row about a reminder list. Right.
- 24-new-unit-end.png: NEW package: the unit at its end: cells 2 and 3, 'Change the cell', 'Correct the unit', 'Archive the unit', 'A checklist is recorded on this unit: it can be archived, not deleted.' Nothing after it; nothing about a reminder list. Right.
- 25-new-history.png: NEW package: 'Past checklists' kept: '2026-12-10 05:54 / Predive Checklist / In progress' (run B) and '2026-12-10 05:51 / Predive Checklist / Aborted / Do not dive / 3 warnings recorded' (run A). Same as picture 13 (old package). Right.
- 26-new-recA-top.png: NEW package: the record of run A opens: 'Aborted / Do not dive', 'Reason given for the abort: Invented reason for the test', 'Unit: Invented Package Ten Unit', Draft notice, 'Diver: nothing entered', 'Date: 2026-12-10 05:51', 'Dive Location: Invented Reef Ten A', the header values 'Value: nothing entered', 'Dive Buddy: nothing entered'. Same as picture 14 (old package). Right.
- 27-new-recA-R22.png: NEW package: the OLD record of run A at step 14: '14. Note surface interval before this dive: ____', 'Not answered (optional step)', 'Value: nothing entered' (the note 'This value cannot be entered...' is GONE); steps 15, 16 'Value: nothing entered'. Right (as its reviewer expects).
- 28-new-recA-end.png: NEW package: end of the record of run A: steps 33, 34 ('The timer was not run.'), reminders 35, 36, 'The diluent tank is NOT an adequate gas supply for emergency situations.', 'Free notes: nothing entered'. No line about a fingerprint or its check, on this screen or anywhere in the dumps of the record (grep of 'fingerprint|match|hash': none). Same as picture 16. Right.
- 29-F-a-row-empty.png: NEW package, run B, step 14 (row R22) EMPTY: '14. Note surface interval before this dive: ____', 'Not answered (optional step)', 'Value', two fields side by side: [121,729][326,817] with 'h' and [343,729][548,817] with 'min', both empty; 'Optional' under them. No note 'cannot be entered'. Right.
- 30-F-b-1h30.png: NEW package, run B, step 14: hours field touched, '1' typed (adb shell input text; the sentence then read '...: 1 h 0 min'), minutes field touched, '30' typed: the fields show '1' h and '30' min (focus); the sentence reads '14. Note surface interval before this dive: 1 h 30 min'; 'Optional' is GONE; still 'Not answered (optional step)', '0 / 34'. Right.
- 31-F-c-after-kill.png: NEW package, after 'am force-stop' and a new start (disclaimer, 'Accept'): the app opens run B with step 14 at the top: the sentence '14. Note surface interval before this dive: 1 h 30 min', fields '1' h and '30' min KEPT, no 'Optional'. (A thin green border runs around the whole picture, and around 32 and 33 too. As far as I can tell the device draws it, not the application; the later pictures do not have it.) Right.
- 32-F-d-75-focused.png: NEW package, step 14: the minutes field touched, cleared with KEYCODE_MOVE_END then two KEYCODE_DEL (the sentence went to '1 h 0 min' when it was empty), '75' typed: fields '1' h and '75' min (focus); the sentence back to '14. Note surface interval before this dive: ____'; 'Optional' back; no line about the minutes while the field has the focus. Right.
- 33-F-d-75-unfocused.png: NEW package, step 14: the menu of the bar opened ('Abort / Do not dive', 'Cancel the checklist') and closed with the back key: no field has the focus; fields '1' h and '75' min; the sentence '14. Note surface interval before this dive: ____'; 'Optional'; under it, with the question-mark icon, 'The minutes go from 0 to 59.' Right.
- 34-F-d-75-after-kill.png: NEW package, after another 'am force-stop' and start ('Accept'): step 14: fields '1' h and '75' min KEPT; sentence '...: ____'; 'Optional'; 'The minutes go from 0 to 59.' Right.
- 35-F-e-1h5.png: NEW package, step 14: minutes cleared (MOVE_END + two DEL) and '5' typed: fields '1' h and '5' min (focus); the sentence '14. Note surface interval before this dive: 1 h 5 min'; 'Optional' gone; the line about the minutes gone. Right.
- 36-F-f-cleared.png: NEW package, step 14: both fields cleared (MOVE_END + two DEL in each), focus removed (menu opened and closed): both fields empty with 'h' and 'min'; the sentence '...: ____'; 'Optional' back; no minutes line. Right.
- 37-F-g-2h.png: NEW package, step 14: both empty, '2' typed in the hours only, focus removed: fields '2' h and empty min; the sentence '14. Note surface interval before this dive: 2 h 0 min'; no 'Optional'. Right.
- 38-F-h-200.png: NEW package, 200% (font_scale read back '2.0'), step 14 scrolled: '...interval before this dive: 2 h 0 min', 'Not answered (optional step)', 'Value', the hours field '2' 'h' [121,579][548,681] and UNDER it the minutes field 'min' [121,698][548,799]: stacked one under the other, both whole, units whole. Right.
- 39-F-h-200-whole.png: NEW package, 200%: the whole row 14: '14. Note surface interval before this dive: 2 h 0 min' on four lines (the line breaks between '0' and 'min': 'this dive: 2 h 0' / 'min'), 'Not answered (optional step)', 'Value', the two fields stacked and whole. Nothing cut. Right (the break inside '2 h 0 min' is noted).
- 40-runB-end-before.png: NEW package, run B (step 14 at 1 h 30 min, font_scale back to '1.0'), the end of the list: step 34's timer, reminders 35 and 36, 'The diluent tank is NOT an adequate gas supply for emergency situations.', 'Free notes', the big button 'Are you certain that you correctly checked everything (need I remind you that your life depends on it)?'. '0 / 34'. Right.
- 41-runB-complete-blocked.png: NEW package, run B with nothing ticked: the big button opens 'Final confirmation': 'Predive Checklist', 'Unit: Invented Package Ten Unit', 'What stops the completion', first lines: 'Step 1: Check that diluent/bailout system is in perfect working order / Not answered: this step is not optional.', 'Step 2: Check that bailout system is appropriate for the planned dive depth of ____ / Not answered: this step is not optional.', 'Step 3: Check age of sensors / Not answered...', 'Step 4: ... / Not answered...', 'Step 5: Analyse O2 cylinder: ____% O2 / Not answered...', step 6. Right.
- 42-final-after-ticks.png: NEW package, run B after a touch on each of the 34 boxes ('34 / 34'): 'Final confirmation', 'What stops the completion': 'Step 4: ... / Missing: cell 2, MV.', 'Step 4: ... / Missing: cell 3, MV.', 'Step 5: Analyse O2 cylinder: ____% O2 / Missing: the value of this step.', 'Step 6: Note diluent ... / Missing: the value of this step.', step 7 .... Right.
- 43-runB-step30-actual.png: NEW package, run B while the values were filled (all INVENTED, the fixtures of integration_test/outcomes_test.dart: step 4 cells 10.3/10.6/10.9; step 5 '98.7'; step 6 'Invented diluent 19/41'; step 16 '6.5'; step 28 '207'; step 29 '193'; step 30 'Actual' 47.2/48.4/49.6): step 29 'Passed', 'Value 193 bar'; step 30 ticked 'Passed', Linearity Worksheet, Cell 1 'Actual' '47.2 mV', 'MV: 10.3 mV', '/ .21: —', '%: 96.23', blue Info. '31 / 34' (the optional steps 7, 9 and 14 were set back to 'Not answered' by a second touch). Right.
- 44-final-ready.png: NEW package, run B, the big button again: 'Final confirmation', 'Predive Checklist', 'Unit: Invented Package Ten Unit', 'Warnings that will be recorded': 'Step 4: ...' with 'Cell 1: Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.' and the same for cells 2 and 3; 'Failed steps' 'None.'; 'Skipped steps' 'An optional step left unanswered is recorded as skipped.' Nothing stops the completion any more. Right.
- 45-final-ready-end.png: NEW package, the end of 'Final confirmation': skipped 'Step 7: ...', 'Step 9: ...', 'Step 14: Note surface interval before this dive: 1 h 30 min' (the line breaks between '1 h' and '30 min'); 'Once completed, it can no longer be changed.'; the big button 'Are you certain that you correctly checked everything (need I remind you that your life depends on it)?'; 'Aborted / Do not dive'. Right.
- 46-after-completion-1.png: NEW package, the screen after the completion of run B, whole (nothing to scroll; the dump has only these nodes): title 'Checklist completed', 'Always perform a bubble check.', 'Always know your PO2!', 'Done'. NOTHING about a reminder list, no timer. The same, line for line and at the same places, as docs/step-7/trip-device-run/pictures-f6c707e/77-after-completion.png (70-closing-final-1.png is the final confirmation, not a completed screen). Right.
- 47-after-done.png: NEW package, after 'Done': the unit with no run in progress: 'Checklists', 'Start Predive Checklist', 'Past checklists', 'Cells', cell 1 ... The dump is IDENTICAL, text and bounds, to that of picture 09 (the OLD package, the unit with no run in progress, after the abort of run A). No reminder heading, row or button. Right.
- 48-history-after-completion.png: NEW package: 'Past checklists': '2026-12-10 05:54 / Predive Checklist / Completed / 3 warnings recorded' (run B) and '2026-12-10 05:51 / Predive Checklist / Aborted / Do not dive / 3 warnings recorded' (run A). Right.
- 49-recB-top.png: NEW package: the record of run B, top: 'Completed' (tick icon), 'Unit: Invented Package Ten Unit', Draft notice, 'Diver: nothing entered', 'Date: 2026-12-10 05:54', 'Dive Location: Invented Reef Ten B', header values 'Value: nothing entered', 'Dive Buddy: nothing entered', steps 1 and 2 'Passed'. Right.
- 50-recB-R22.png: NEW package: the record of run B at step 14: the circle-minus icon, '14. Note surface interval before this dive: 1 h 30 min', 'Skipped / not applicable (optional step)', 'Value: 1 h 30 min' (its accessibility text in the dump: 'Value: 1 hour 30 minutes'); no field that can be typed (no EditText in the dump). Step 15 'Passed (optional step)' 'Value: nothing entered'; step 16 '6.5 kg' 'Value: 6.5 kg'. Right.
- 51-recB-end.png: NEW package: end of the record of run B: steps 33, 34 'Passed (optional step)', 'The timer was not run.', reminders 35, 36, the diluent sentence, 'Free notes: nothing entered'. No line about a fingerprint or its check (none in any dump of the record). Right.
- 52-runC-step26-before.png: NEW package, run C (a new run started only for the timer; no value typed): step 26 '26. Perform negative check on air (should hold .18/.19)', 'Not answered', 'Duration: 60 s, maximum.', 'Start timer', 'The phone will alert at the end of a timer, also when it is locked or the application is in the background.', '(Longer is not necessary and will damage the diaphragm.)'. The shortest timed step (60 s). Right.
- 53-notif-shade.png: NEW package, run C: 'Start timer' of step 26 touched at 06:33:12 UTC (host clock), the home key at once; 75 s later the shade: first 'CCR Checklist • now' with the bell ('Alerted'), 'End of a timer', 'Step 26: 60 s reached.', the app's icon (a box with a tick). dumpsys: importance=4, channel=timer-end, category=alarm, flags=AUTO_CANCEL, when=1796884453005 (06:34:13 UTC, 61 s after the start), isNoisy=true. Right: the timer still alerts.
- 54-older-home.png: OLDER package f996ac3 installed OVER the new one ('adb install -r': 'Performing Streamed Install / Success'; versionCode=1, lastUpdateTime 06:35:13): it starts (disclaimer, 'Accept'); home: 'Your units', 'Invented Package Ten Unit', cells, 'Start Predive Checklist', 'Add a unit' (run C was cancelled before, so no run in progress). Right.
- 55-older-unit-top.png: OLDER package f996ac3 (over the new one): the unit top, no run in progress: 'Checklists', 'Start Predive Checklist', 'Past checklists', 'Cells', cell 1. Its dump is IDENTICAL, text and bounds, to that of picture 47 (the NEW package, same state). Right.
- 56-older-unit-end.png: OLDER package: the unit at its end: cells 2 and 3, 'Correct the unit', 'Archive the unit', 'A checklist is recorded on this unit: it can be archived, not deleted.' Its dump is IDENTICAL to that of picture 24 (the NEW package, end of the unit): the end of the unit screen is the same in both packages. Right.
- 57-older-history.png: OLDER package: 'Past checklists' still there: run B '2026-12-10 05:54 / Completed / 3 warnings recorded' and run A '2026-12-10 05:51 / Aborted / Do not dive / 3 warnings recorded'. Right.
- 58-older-recB-R22.png: OLDER package: the record of run B at step 14: '14. Note surface interval before this dive: 90' (a bare number: the stored 90 minutes, no unit), 'Skipped / not applicable (optional step)', 'Value', question-mark icon, 'This value cannot be entered in this version of the application: the free notes can hold it.' As D91 (e) foresees: an older package shows the value as a bare number of minutes. Expected (a known cost, he is told not to go back).
- 59-new-again-recB-R22.png: NEW package 2d47cce installed again over the older one ('Success'): the record of run B at step 14 again: '14. Note surface interval before this dive: 1 h 30 min', 'Skipped / not applicable (optional step)', 'Value: 1 h 30 min'. The stored value was not changed by the trip through the older package. Right.

## 3. His package first, with a history, then the new one over it
- **His package:** /home/arnaud/Code/universal-ccr-checklist/build/trip/universal-ccr-checklist-trip-f996ac3.apk
  - sha256 `dc5b308d5eb110ac0f90c641906bc6061681331266092516636d0b4ca8f56bda`, as expected.
  - `adb install -r` gave "Performing Streamed Install / Success".
- **What I did in it.** Every value is INVENTED:
  - Accepted the disclaimer.
  - Added the unit "Invented Package Ten Unit" (Sidewinder, 3 cells).
  - Entered three galvanic cells with no manufacture date, installed 2026-11-18.
- **Notifications were allowed earlier than the brief planned.** After cell 1 was saved, the unit showed its own notice about notifications. A blind tap of mine landed on its "Allow notifications", and I answered Android's dialog "ALLOW" (POST_NOTIFICATIONS granted=true, USER_SET). So notifications were allowed from the unit's notice, not from a timed step. The outcome is the same permission.
- **Run A:**
  - Started from the unit and chose Metric.
  - Typed the location "Invented Reef Ten A" and the air readings 10.3, 10.6 and 10.9.
  - At step 14, the old package shows "Value" and "This value cannot be entered in this version of the application: the free notes can hold it." (picture 07).
  - Aborted it from the menu with the reason "Invented reason for the test". The app said "The checklist is aborted and is kept in the past checklists."
  - I chose the abort because it is the quickest way to a closed run. Completing it would have needed every step.
- **Run B:**
  - Started a new run, typed "Invented Reef Ten B" and cell 1 = 10.3.
  - `appops set … SCHEDULE_EXACT_ALARM allow`, read back as "SCHEDULE_EXACT_ALARM: allow".
  - Home key, then back through the launcher. Step 26 read "The phone will alert at the end of a timer…".
  - Left it in progress with the home key.
- **History and old record:** pictures 13 to 16. The record of run A at step 14 shows the old note.
- **The install over:** `adb install -r universal-ccr-checklist-trip-2d47cce.apk` gave "Performing Streamed Install / Success".
  - firstInstallTime 05:48:55, lastUpdateTime 05:59:38.
  - POST_NOTIFICATIONS granted=true. SCHEDULE_EXACT_ALARM: allow.
- **Right.**

## 4. After the install over
- **(a) Everything was kept.**
  - The disclaimer came back, because "Do not show anymore" was never ticked. After "Accept", the app opened run B at step 4 with cell 1 "10.3".
  - The top of run B kept "Invented Reef Ten B", Time 05:54.
  - Home: "Checklist in progress: Predive Checklist, Invented Package Ten Unit, 2026-12-10".
  - The unit: "A checklist is in progress on this unit: Predive Checklist, 2026-12-10." The three cells read "Galvanic cell / Manufacture date not entered / Installed 2026-11-18".
  - The history lists run B "In progress" and run A "Aborted / Do not dive / 3 warnings recorded".
  - **Right.**
- **(b) The old record opens.** At step 14 it reads "14. Note surface interval before this dive: ____ / Not answered (optional step) / Value: nothing entered".
  - The record shows no line about its fingerprint or its check, neither in the old package nor in the new one. None of the dumps contains "fingerprint", "match" or "hash".
  - **Right**, as the reviewer expects. But the "fingerprint check says it matches" that both F reports mention is not visible on this screen.
- **(c) Task E shows nothing on a Sidewinder.**
  - Unit top with a run in progress: the new dump (picture 22) is identical to the old one (picture 12), every text and every position.
  - Middle and end (pictures 23 and 24): cells, "Correct the unit", "Archive the unit", "A checklist is recorded on this unit: it can be archived, not deleted." The end is identical to the older package's (picture 56).
  - Home (picture 20) matches pictures-f996ac3/14 line for line.
  - **pictures-f996ac3 has no picture 15.** So for the unit screen I compared against my own pictures of the old package in the same state instead.
  - No new heading, row or button, and nothing moved. **Right.**

## 5. Task F, row R22 = step 14 on the screen
- **(a) Empty** (picture 29): "14. Note surface interval before this dive: ____", "Not answered (optional step)", "Value", then two fields side by side, "h" and "min", then "Optional". There is no "cannot be entered" note. **Right.**
- **(b) Typing.** I touched the hours field and typed 1 (`adb shell input text`), then touched the minutes field and typed 30.
  - The sentence reads "14. Note surface interval before this dive: 1 h 30 min" and "Optional" is gone. After the 1 alone it read "1 h 0 min".
  - This device draws no on-screen keyboard, so I could not try the keyboard's own key that moves from hours to minutes. I could not check the numeric keyboard either.
  - **Right.**
- **(c) Kill.** After `am force-stop` and a new start (disclaimer, Accept), the app reopened run B with step 14 at the top. It still showed 1 and 30 and the sentence "…: 1 h 30 min" (picture 31). **Right.**
- **(d) 75 in the minutes.** I cleared the minutes field with KEYCODE_MOVE_END and then two KEYCODE_DEL, and typed 75.
  - While the field has the focus: the sentence shows "____", "Optional" is back, and there is no line about the minutes.
  - After I opened and closed the menu of the bar: "The minutes go from 0 to 59." appears under "Optional", with a question-mark icon.
  - After a kill and a new start, the fields still show 1 and 75, with the same lines.
  - **Right.**
- **(e) 5 in the minutes:** "…: 1 h 5 min". **Right.**
- **(f) Both fields cleared:** "____" and "Optional" are back. **Right.**
- **(g) 2 in the hours only:** "…: 2 h 0 min". **Right.**
- **(h) 200%.** `font_scale` read back "2.0".
  - The two fields stack: h at [121,579][548,681] and min at [121,698][548,799]. Both are whole and nothing is cut (pictures 38 and 39).
  - The sentence wraps "this dive: 2 h 0" / "min".
  - Back to 1.0, read back "1.0".
  - **Right**, with the break inside "2 h 0 min" noted.

## 6. A record with the value, and task E after a completion
- I set the value to 1 h 30 in run B and touched the big button. The first lines of "What stops the completion" were:
  - "Step 1: Check that diluent/bailout system is in perfect working order / Not answered: this step is not optional."
  - "Step 2: Check that bailout system is appropriate for the planned dive depth of ____ / Not answered: this step is not optional."
  - "Step 3: Check age of sensors / Not answered: this step is not optional."
- **I completed run B.**
  - I touched every box: 34/34.
  - The confirmation then listed only missing values. I typed the fixtures of integration_test/outcomes_test.dart, all INVENTED:
    - step 4: cells 2 and 3, MV 10.6 and 10.9;
    - step 5: 98.7;
    - step 6: "Invented diluent 19/41";
    - step 16: 6.5;
    - step 28: 207;
    - step 29: 193;
    - step 30: Actual 47.2, 48.4 and 49.6.
  - Steps 7 and 9 are optional and asked for a value once ticked. The fixtures have no value for them, so I set them back to "Not answered" with a second touch rather than invent one.
  - I also set step 14 back to unticked, as wave-2-report-f item 6 describes.
- **The final confirmation** (pictures 44 and 45):
  - "Warnings that will be recorded": the three "Info: Its manufacture date is missing…".
  - "Failed steps: None."
  - "Skipped steps": Step 7, Step 9, and "Step 14: Note surface interval before this dive: 1 h 30 min".
  - "Once completed, it can no longer be changed."
- **The screen after the completion** (picture 46), whole: "Checklist completed", "Always perform a bubble check.", "Always know your PO2!", "Done".
  - It is identical to pictures-f6c707e/77-after-completion.png. (70-closing-final-1.png is a final-confirmation screen, not a completed one.)
  - Nothing about a reminder list, no timer.
  - After "Done", the unit screen is identical to the old package's (pictures 47 and 09).
  - **Right.**
- **The record of run B** (picture 50): "14. Note surface interval before this dive: 1 h 30 min", "Skipped / not applicable (optional step)", "Value: 1 h 30 min". Its accessibility text is "Value: 1 hour 30 minutes". There is no field that can be typed. **Right.**

## 7. A timer still alerts
I started run C only for this. Step 26 is the shortest timed step (60 s). I touched "Start timer" at 06:33:12 UTC and pressed the home key at once.

The shade (picture 53) shows "CCR Checklist • now", the bell, "End of a timer", "Step 26: 60 s reached.". The output of `adb shell dumpsys notification --noredact | grep -A 12 io.github.arnauddupuis.universalccrchecklist`, abridged:
```
NotificationRecord(...: pkg=io.github.arnauddupuis.universalccrchecklist user=UserHandle{0} id=2000100026 tag=null importance=4 key=0|io.github.arnauddupuis.universalccrchecklist|2000100026|null|10120: Notification(channel=timer-end shortcut=null contentView=null vibrate=null sound=null defaults=0 flags=AUTO_CANCEL color=0x00000000 category=alarm vis=PRIVATE))
  uid=10120 userId=0
  opPkg=io.github.arnauddupuis.universalccrchecklist
  icon=Icon(typ=RESOURCE pkg=io.github.arnauddupuis.universalccrchecklist id=0x7f070067)
  flags=AUTO_CANCEL
  ...
  when=1796884453005/1796884453005
  ...
stats=SingleNotificationStats{... requestedImportance=4, naturalImportance=4, isNoisy=true}
NotificationChannel{mId='timer-end', mName=Timer alerts, ..., mImportance=4, ..., mAudioAttributes=AudioAttributes: usage=USAGE_ALARM ...}
```
- `when` is 06:34:13 UTC, 61 s after the start.
- I then cancelled run C from the menu ("Cancel this checklist? / It is deleted and is not recorded." → "The checklist is cancelled and is not recorded.").
- **Right.**

## 8. Going back to the older package
- `adb install -r` of f996ac3 over the new package was **accepted**: "Performing Streamed Install / Success" (versionCode=1, lastUpdateTime 06:35:13).
- The older package starts. Home, unit, cells and history (run B "Completed", run A "Aborted / Do not dive") are all there (pictures 54 to 57).
- The record of run B at step 14 (picture 58) reads **"14. Note surface interval before this dive: 90"**. Under it: "Value" and "This value cannot be entered in this version of the application: the free notes can hold it."
- This is the bare number of minutes that D91 (e) foresees, so it is expected. To a reader it is wrong: "90" with no unit.
- I then installed the new package over it again ("Success"). The record shows "Value: 1 h 30 min" again (picture 59). **Right.**

## What still looks wrong, in the order a diver would mind
1. **Android accepts an older package over this one**, because every package has versionCode 1. It then shows his surface interval as a bare "90" with no unit, with the old "cannot be entered" note. D91 (e) knows this cost and he is told not to go back. Nothing on the phone stops it.
2. **The record shows no line about its fingerprint check.** Both F reports say "the fingerprint check must say it matches". No such text exists on the record screen of this package, old record or new.
3. **The duration breaks across lines** in a few places:
   - at 200%: "…this dive: 2 h 0" / "min";
   - on the final confirmation at 100%: "…: 1 h" / "30 min".

   A minor point of reading.
4. **The hardware back key did not leave a run** (picture 12 note). In the old package, after a return through the launcher, the arrow of the bar worked and the key did nothing. I did not check this in the new package. It is not new to this change as far as I can tell.

## What I could not do, and why
- **The keyboard:** this cloud device draws no on-screen keyboard. So I could not try:
  - the numeric keyboard;
  - the keyboard's action key from hours to minutes;
  - closing the keyboard with Back (review item 4). I removed the focus by opening and closing the menu of the bar instead.
- **TalkBack** was not run (review item 5). I only read the accessibility texts from the dumps: the record reads "Value: 1 hour 30 minutes", and the run's step 14 checkbox reads "Step 14, Note surface interval before this dive: 1 h 30 min, Not answered (optional step): touch to mark it passed". The two fields' own spoken labels ("hours"/"minutes") are not in the dumps.
- **Review item 3,** a kill between two keystrokes from the recents screen, was not done. I killed with `am force-stop` after the values had settled.
- **Device artefact:** pictures 31 to 33 have a thin green frame around the whole screen. As far as I can tell the device draws it, not the app.

## The instance
- `gmsaas instances stop b6fd5f37-00db-4e6d-b4c1-1e40f00bcdcb` exited 0.
- `gmsaas instances list` after the stop:
  ```
  UUID                                  NAME             ADB SERIAL    STATE
  ------------------------------------  ---------------  ------------  --------
  d2e32707-e1b8-4ed2-9606-9593fe0f6a9c  demo-android-16  0.0.0.0       RECYCLED
  ```
- trip-dt-package-10 is no longer listed. demo-android-16 is not ours and I did not touch it.
- font_scale was back to 1.0 before the stop.

## Checkout at the end
- `GIT_OPTIONAL_LOCKS=0 git status --short` in /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d: empty.
- `git status --short` of the main checkout: empty.
- Untracked output, all git-ignored: build/app/outputs/flutter-apk/app-release.apk and the rest of build/, .dart_tool/, android/.gradle and the other ignored android/ files.

## Files
Everything is in /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-10/ (about 75 MB, mostly the package):
- the package copy, universal-ccr-checklist-trip-2d47cce.apk;
- index.md and the 59 pictures;
- one log per command: 1-*, 2-*, 3-*, 6-ticks.log, 7-notif-timer.log, 8-*, 9-stop.log, 9-list-after.log;
- instance.txt;
- dumps/ and gen/;
- my helper scripts (a.sh, d.sh, shot.sh, seek.sh, sw.sh, t.sh, idx.sh, find.py, ui.py, box.py, timer.sh), copied and adapted from dt-trip-package-9.

## Questions for Arnaud
none
