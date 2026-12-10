# Device test of the trip package 9 (commit f996ac3, round K10)

## Results to read first
- **Both faults of D88 are corrected on the device.**
  - "Not now" with the list at its top leaves no empty band. "Diver:" moves to [22,187][548,275], just under "0 / 34". That is the same place as when no box is shown. Package 8 left about 280 px there.
  - "Go to the positive check" and "Not now" are both plain dark text buttons, like the buttons of the unit notice. Neither is a grey pill.
- **Android accepted the install over his package** ("Success"). The unit, its cells, the run in progress, the location and the three readings were all kept. POST_NOTIFICATIONS is still granted.
- **The timer still alerts.** A notification was posted both times, once with the app in the background and once with the screen asleep.
- **The permissions are the same as for package 8.** There is no android.permission.INTERNET, and the signer certificate is the same.
- **One thing looks odd, from an extra test (the reviewer's S1 sequence).** It does not happen in the brief's steps.
  - The sequence: typing with the box shown, then leaving the field, leaves a 259 px band. Then a return to the front after the delay.
  - What happens: the new box comes back with that band still under it. About 280 px of empty space sits between the box and "Diver:" (picture 39).
  - "Not now" then removes both, and no band is left (picture 40).
- I stopped the instance and checked the stop. No tracked file of the checkout changed.

## Checkout
- Path: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_b0d852c5-ad3-1
- `git rev-parse HEAD` gave f996ac3d7488eb6b8d20966f9fc34cd277edc84b, before and at the end.
- `git status --short` was empty before and is empty at the end.
- The build wrote only to paths git ignores: build/, .dart_tool/ and the android/ files.
- The main checkout: I only read build/trip/universal-ccr-checklist-trip-23bffec.apk there. Its `git status --short` is empty.

## 1. Checklist files generated again (D70 (a))
- `python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen` exited 0. It wrote app-texts.json, cell-types.json and sidewinder.json.
- `cmp` against assets/checklists/ gave "same" for all three files, each with exit 0.
- Logs: 1-generate.log and 1-cmp.log.

## 2. The build
- `flutter build apk --release` exited 0. Its last lines:
  ```
  Running Gradle task 'assembleRelease'...                           48.0s
  ✓ Built build/app/outputs/flutter-apk/app-release.apk (69.7MB)
  ```
- build/app/outputs/flutter-apk/app-release.apk is 69748739 bytes.
  - sha256: `dc5b308d5eb110ac0f90c641906bc6061681331266092516636d0b4ca8f56bda`
- **The copy:** /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-9/universal-ccr-checklist-trip-f996ac3d7488eb6b8d20966f9fc34cd277edc84b.apk
  - 69748739 bytes
  - sha256 `dc5b308d5eb110ac0f90c641906bc6061681331266092516636d0b4ca8f56bda`, the same as the build.
- **`aapt2 dump badging`** (build-tools 36.0.0), exit 0:
  - `package: name='io.github.arnauddupuis.universalccrchecklist' versionCode='1' versionName='1.0.0'`
  - `minSdkVersion:'34'`, `targetSdkVersion:'36'`
  - `application-label:'CCR Checklist'`
- **`aapt2 dump permissions`**, exit 0. `diff` against the log of package 8 is empty (exit 0). `grep -c INTERNET` gives 0.
  ```
  package: io.github.arnauddupuis.universalccrchecklist
  uses-permission: name='android.permission.RECEIVE_BOOT_COMPLETED'
  uses-permission: name='android.permission.SCHEDULE_EXACT_ALARM'
  uses-permission: name='android.permission.VIBRATE'
  uses-permission: name='android.permission.POST_NOTIFICATIONS'
  permission: io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION
  uses-permission: name='io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'
  ```
- **`apksigner verify --print-certs`**, exit 0. The SHA-256 digest is the same as in trip-release-package-8.md:
  - `Signer #1 certificate DN: C=US, O=Android, CN=Android Debug`
  - `Signer #1 certificate SHA-256 digest: a95198205ad999f7f152e50013bcd07cbb1efb7cbac7ed6619cf1293dfdbd6c2`

## The device
- `gmsaas doctor` exited 0: "Authentication OK. Android SDK OK."
- The list before the start showed only demo-android-16, RECYCLED. It is not ours and I did not touch it.
- `gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb trip-dt-package-9 --max-run-duration 120` exited 0.
  - It gave `57d31682-ab3c-457c-bde1-58d914361f02`.
  - `instances get` showed it ONLINE.
- `adbconnect` exited 0 and gave localhost:42879. `adb devices` showed `localhost:42879 device`.
- The device: Android 16, 570x1230 px at 220 dpi.
- I ran `wm dismiss-keyguard` and `svc power stayon true`.
- The instance id is noted in instance.txt in the scratch folder.

## 3. His package first, then the new one over it
- **The old package:** /home/arnaud/Code/universal-ccr-checklist/build/trip/universal-ccr-checklist-trip-23bffec.apk
  - sha256 `8a1324e51c8ee5cce250c588bc01b99b6c4aa88d49c400cbc3dc02099c117064`
  - `adb install -r` gave "Performing Streamed Install / Success".
- **What I did in it.** Every value is INVENTED:
  - Accepted the disclaimer.
  - Added the unit "Invented Package Nine Unit" (Sidewinder, 3 cells).
  - Entered three galvanic cells with no manufacture date, installed 2026-11-18.
  - From the unit screen, started "Predive Checklist" and chose Metric.
  - Typed the location "Invented Reef Nine".
  - At step 4, typed the air readings 10.3, 10.6 and 10.9.
    - Cell 1 first got "10.310.6", because the layout shifted while I typed.
    - I corrected it to "10.3" before leaving the field.
  - At step 26, touched "Allow notifications", then Android's "ALLOW". Read back: `POST_NOTIFICATIONS: granted=true, flags=[ USER_SET|USER_SENSITIVE_WHEN_GRANTED|USER_SENSITIVE_WHEN_DENIED]`.
  - Ran `appops set … SCHEDULE_EXACT_ALARM allow`. Read back: `SCHEDULE_EXACT_ALARM: allow`.
  - Left the app and came back.
  - Left the run in progress with the home key.
- **The install over.** `adb install -r universal-ccr-checklist-trip-f996ac3d7488eb6b8d20966f9fc34cd277edc84b.apk` gave:
  ```
  Performing Streamed Install
  Success
  ```
  - `firstInstallTime=2026-12-10 03:01:54`, `lastUpdateTime=2026-12-10 03:07:56`
  - `android.permission.POST_NOTIFICATIONS: granted=true, flags=[ USER_SET|USER_SENSITIVE_WHEN_GRANTED|USER_SENSITIVE_WHEN_DENIED]`
  - `SCHEDULE_EXACT_ALARM: allow`
- **What was kept:**
  - The disclaimer showed again, because "Do not show anymore" was never ticked.
  - After "Accept", the app opened the run by itself at step 4. Cells 1 to 3 read 10.3, 10.6 and 10.9 mV.
  - The location "Invented Reef Nine" was kept.
  - The home screen read "Checklist in progress: Predive Checklist, Invented Package Nine Unit, 2026-12-10", with "Continue the checklist".
  - The unit read "A checklist is in progress on this unit: Predive Checklist, 2026-12-10.".
  - The three cells still read "Galvanic cell / Manufacture date not entered / Installed 2026-11-18".

## Index of the pictures (index.md, whole)
Folder: /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-9. Every value typed is INVENTED.

- 01-old-disclaimer.png: OLD package 23bffec, fresh install, font_scale 1.0: 'Universal CCR Checklist', 'The application does not replace the manufacturer's procedures or proper rebreather training.', 'Do not show anymore' (not ticked), 'Accept'. Right.
- 02-add-unit.png: OLD package: 'Add a unit', 'Sidewinder' chosen, Draft notice, 'Name' 'Invented Package Nine Unit' (INVENTED), '3 cells', 'Create the unit'. Right.
- 03-old-cell1-filled.png: OLD package: 'New cell', 'Unit: Invented Package Nine Unit', 'Position 1', 'Galvanic cell' chosen, 'Manufacture date, optional' left EMPTY, 'Installation date, optional' '2026-11-18' (INVENTED). Saved; cells 2 and 3 entered the same way. Right.
- 04-old-unit-three-cells.png: OLD package: the unit scrolled to its cells: 'Cell 1 · Galvanic cell', 'Manufacture date not entered', 'Installed 2026-11-18' (INVENTED), blue 'Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.', 'Change the cell'; the same for cells 2 and 3. Right.
- 05-old-run-top.png: OLD package: 'Start Predive Checklist on Invented Package Nine Unit', dialog 'Metric or Imperial' answered 'Metric': the new run: '0 / 34', 'Diver:' [22,187][548,275], Date 2026-12-10, Time 03:04, 'Dive Location:' empty, 'Planned Depth:' 'Value m' 'Optional', 'Planned Set Point:' 'Value bar', 'Today's Dive Number:'. Right.
- 06-old-air-three.png: OLD package, run in progress: location 'Invented Reef Nine' typed in the header (INVENTED); step 4 worksheet in air: Cell 1 '10.3 mV', Cell 2 '10.6 mV', Cell 3 '10.9 mV' with the focus (INVENTED, the fixtures of integration_test/outcomes_test.dart); '/ .21: —', 'Actual:', '%:', blue Info under each cell. (Cell 1 first received '10.310.6' by a layout shift during typing; corrected to '10.3' with DEL keys before leaving the field.) Right.
- 07-old-timed-step.png: OLD package: step 26 (text '26. Perform negative check on air (should hold .18/.19)' scrolled just above), 'Not answered', 'Duration: 60 s, maximum.', 'Start timer', grey box 'The phone will not sound, vibrate or alert at the end of a timer, also when it is locked or the application is in the background: notifications are not allowed.', 'Allow notifications', the note '(Longer is not necessary and will damage the diaphragm.)' at its old place x 55. Right (old package).
- 08-old-android-dialog.png: OLD package: Android's dialog 'Allow CCR Checklist to send you notifications?', 'ALLOW', 'DON'T ALLOW'. 'ALLOW' touched. Right.
- 09-old-timer-will-alert.png: OLD package: after 'ALLOW' (POST_NOTIFICATIONS granted=true, USER_SET), 'appops set ... SCHEDULE_EXACT_ALARM allow' (read back 'SCHEDULE_EXACT_ALARM: allow'), home key and back through the launcher: step 26 'Duration: 60 s, maximum.', 'Start timer', 'The phone will alert at the end of a timer, also when it is locked or the application is in the background.', the note at x 55. Right.
- 10-old-run-top.png: OLD package: top of the run in progress: '0 / 34', 'Diver:' empty [22,187][548,275], Date 2026-12-10, Time 03:04, 'Dive Location:' 'Invented Reef Nine' (INVENTED). Left with the home key. Right.
- 11-new-first-screen.png: NEW package f996ac3 installed over (adb install -r: 'Success'), first start: the disclaimer again ('Do not show anymore' was never ticked), 'Accept'. Right.
- 12-new-run-reopened.png: NEW package, after 'Accept': the application opens the run in progress by itself at step 4: '0 / 34', '4. Turn on computer, note millivolts and fill in column 1 and 2 of Linearity Worksheet', 'Not answered', Cell 1 '10.3 mV', Cell 2 '10.6 mV' kept (INVENTED). No box of the offer (last change a few minutes ago). Right.
- 13-new-run-top.png: NEW package: top of the run kept: '0 / 34', 'Diver:' empty [22,187][548,275], Date 2026-12-10, Time 03:04, 'Dive Location:' 'Invented Reef Nine' (INVENTED). No box. Cell 3 '10.9' also kept (dump n1). Right.
- 14-new-home-in-progress.png: NEW package: home screen: 'Checklist in progress: Predive Checklist, Invented Package Nine Unit, 2026-12-10', 'Continue the checklist', 'Your units', unit card 'Invented Package Nine Unit', 'Sidewinder', 'Default unit', Draft banner, the three cells 'Galvanic cell' each with the blue Info. Right.
- 15-new-unit-in-progress.png: NEW package: the unit scrolled a little: 'A checklist is in progress on this unit: Predive Checklist, 2026-12-10.', 'Continue the checklist', 'Past checklists', 'Cells', 'Cell 1 · Galvanic cell / Manufacture date not entered / Installed 2026-11-18' (and cell 2, cell 3), blue Info under each. Right.
- 16-new-step26-before-timer.png: NEW package: step 26 '26. Perform negative check on air (should hold .18/.19)' [121,438][427,562], 'Not answered', 'Duration: 60 s, maximum.', 'Start timer' [143,617][303,705], 'The phone will alert at the end of a timer, also when it is locked or the application is in the background.', the note at x 143. The shortest timed step (sidewinder.json: 60 s maximum; others 3 min default, 5 min minimum). Right.
- 17-new-notif-shade.png: NEW package, timer after the install over: 'Start timer' of step 26 touched at 03:10:09 UTC, the home key at once; 72 s later the shade: first 'CCR Checklist • now' with the bell, 'End of a timer', 'Step 26: 60 s reached.', icon a box with a tick. dumpsys: importance=4, channel=timer-end, category=alarm, when=1796872270005 (03:11:10 UTC, 61 s after the start). Right: the timer still alerts.
- 18-new-step26-ended.png: NEW package: back in the run after the end: step 26 'Duration: 60 s, maximum.', 'Time reached: 1:00.', 'Run again' [143,661][296,749], the alert line, the note. Still 'Not answered', '0 / 34'. Right.
- 19-new-after-wake.png: NEW package, timer with the screen asleep: 'Run again' at 03:11:47 UTC, KEYCODE_SLEEP at once (dumpsys power 'mWakefulness=Asleep' at 3 s and at 70 s); notification posted while asleep: importance=4, channel=timer-end, category=alarm, 'End of a timer', 'Step 26: 60 s reached.', seen=false, when=1796872368003 (03:12:48 UTC, 61 s); then KEYCODE_WAKEUP and 'wm dismiss-keyguard': the run, step 26 'Time reached: 1:00.', 'Run again'; the app's icon in the status bar. Right.
- 20-top-no-box.png: Point 5, before any clock change: top of the run, last change 03:12:48 UTC (timer end), now 03:13: NO box; '0 / 34', then 'Diver:' [22,187][548,275] directly (the no-box place of the first field). Right.
- 21-5a-box.png: Point 5 (a): clock +7 h (03:13:30 -> 10:13:31 GMT, 'cmd alarm set-time'), home key before, back through the launcher, the run at its top: a blue info box under '0 / 34', pinned above the list, drawn y about 176-412: sentence [44,193][532,292] 'This checklist was last changed 6 h ago or more. The earlier ticks stay as they are. The positive check can be done again.'; buttons 'Go to the positive check' [172,308][415,396] and 'Not now' [426,308][532,396], BOTH plain dark text on the blue, no grey pill, like 'Allow notifications' / 'Not now' of the unit notice (pictures-8f15eed/08) and unlike the grey pill of pictures-560796d/32. The list (ScrollView) from y 424; 'Diver:' [22,446][548,534]. Right.
- 22-5b-after-notnow-top.png: Point 5 (b): 'Not now' touched with the list at its top: the box is gone; '0 / 34' then 'Diver:' at [22,187][548,275] directly under the counter (before: [22,446][548,534] under the box; with no box, picture 20: [22,187][548,275], the same); Date [22,297], Time [22,396], 'Dive Location:' 'Invented Reef Nine' [22,506]. NO empty band (package 8 left ~280 px, pictures-560796d/33). '0 / 34' unchanged. Right.
- 23-5c-box-far-before.png: Point 5 (c), before: back key from the run (to the unit screen), 'Continue the checklist': the run opens again at step 4 and the box is BACK at once (no clock change was needed: the last change, 03:12:48, is still 7 h before 10:15). The list scrolled far down to step 17 (the middle of the 34) with the box shown: box [44,193][532,292] / buttons y 308-396; list from y 424; step 16 box [22,457][110,545], step 17 box [22,718][110,806] text [121,718][427,842], step 18 [22,864][110,952], step 19 [22,1009][110,1097], step 20 [22,1155].
- 24-5c-after-notnow-far.png: Point 5 (c), after 'Not now' far down: the box is gone; the rows at the SAME place: step 16 box [22,457][110,545], step 17 [22,718][110,806], step 18 [22,864][110,952], step 19 [22,1009][110,1097], step 20 [22,1155] (all equal to picture 23); the list now starts at y 165 and step 15 '15. Note CNS before this dive: ____' fills the room left by the box above. '0 / 34'. Right.
- 25-5d-box-top.png: Point 5 (d), before: back key, 'Continue the checklist' (the box back with no clock change), scrolled to the top: box [44,193][532,292], 'Go to the positive check' [172,308][415,396], 'Not now' [426,308][532,396], list from y 424, 'Diver:' [22,446][548,534]. '0 / 34'. Right.
- 26-5d-after-go.png: Point 5 (d): 'Go to the positive check' touched from the top: the box is gone; step 31 at the top of the list: box [22,176][110,264], '31. Perform positive check. Check that cells maintain above 1.00' [121,176][427,333], 'Not answered', 'Duration: 3 min, minimum.' [143,344][526,377], 'This is the default duration.' [143,388][526,421], 'Start timer' [143,432][303,520] ON the screen, the alert line [143,531][526,630]; then steps 32, 33. Nothing changed: '0 / 34', step 31 'Not answered', its timer not started. Right.
- 27-5d-back-at-top.png: Point 5 (d): after 'Go', the list scrolled back up to its top: '0 / 34' then 'Diver:' [22,187][548,275] directly: NO band at the top. Right.
- 28-5d-return-front-after-go.png: Point 5 (d), extra (reviewer's S2 rule, D88 (c)): after 'Go', home key, clock +7 h (10:16:13 -> 17:16:14 GMT), back through the launcher with the run shown: NO box; '0 / 34', 'Diver:' [22,187]. An answer holds until the run screen is opened again. Right.
- 29-5e-box-top.png: Point 5 (e), before: back key, 'Continue the checklist', scrolled to the top: the box [44,193][532,292] with its two text buttons (y 308-396), list from y 424, 'Diver:' [22,446][548,534], 'Dive Location:' 'Invented Reef Nine' [22,765][548,853]. Right.
- 30-5e-typing-box-stays.png: Point 5 (e): the field 'Dive Location:' touched (FOC) and 'X' typed with 'adb shell input text' (INVENTED): 'Invented Reef NineX'; the box STAYS; the field at the SAME place [22,765][548,853] (before and after); 'Diver:' [22,446] unchanged; the navigation bar black (the field has the focus). Right.
- 31-5e-menu-open.png: Point 5 (e): the menu of the bar opened (three dots): 'Abort / Do not dive', 'Cancel the checklist' (the menu covers the counter). Behind it the box is ALREADY gone (the focus left the field); 'Diver:' still at y 446 and the location 'Invented Reef NineX' at [22,765][548,853]: an empty band where the box was. The navigation bar is light again (no focus).
- 32-5e-menu-closed.png: Point 5 (e): the menu closed (back key): no box; the field 'Dive Location:' 'Invented Reef NineX' at the SAME place [22,765][548,853]; 'Diver:' still [22,446][548,534]: an EMPTY band above 'Diver:' from the counter to y ~446, i.e. 446 - 187 = 259 px (about 188 dp at 220 dpi) more than with no box. Wanted here (the field did not move). Right.
- 33-5e-band-scroll-little.png: Point 5 (e): a swipe of 150 px up: everything moves up by 150 px ('Diver:' 446 -> 296, location 765 -> 615): the band is part of the list's scroll and shrinks on screen to 296 - 187 = 109 px above 'Diver:' (the band scrolls away with the list).
- 34-5e-band-pulled-down.png: Point 5 (e): pulled down as far as it goes after the 150 px scroll: 'Diver:' stays at [22,296][548,384]: the list's top is now 109 px of band above 'Diver:' (the scroll took back 150 of the 259 px; what is left cannot be pulled back down).
- 35-5e-band-after-more-scroll.png: Point 5 (e): another 150 px scroll up (beyond the band) and pulled down again: 'Diver:' at [22,187][548,275], the no-box place: the band is gone once scrolled past. The location 'Invented Reef NineX' kept. Right (the band left by typing is taken back by scrolling and does not come back).
- 36-5f-before-tick.png: Point 5 (f), before: clock +7 h (17:18:03 -> Fri 00:18:04 GMT), back key, 'Continue the checklist': the box; at the very top of the list step 1 is NOT on the screen (the header fields fill it), so the list was scrolled the least that shows step 1 whole (about 756 px down: 'Today's Dive Number:' at y 565 against 1321 at the top with the box): 'Dive Buddy:', 'Optional', step 1 tick [22,928][110,1016], text '1. Check that diluent/bailout system is in perfect working order' [121,928][427,1084], 'Not answered'; step 2 tick [22,1106]. Box shown, '0 / 34'.
- 37-5f-after-tick.png: Point 5 (f): step 1's tick touched: the box is gone at once; step 1 tick [22,928][110,1016] and text [121,928][427,1084] at the SAME place, now ticked, 'Passed'; '1 / 34'; 'Today's Dive Number:' [22,565] the same as before: the rows above did not move; the list now starts at y 165 and 'Planned Depth:' fills the room of the box at the top. Right.
- 38-S1-band-after-typing.png: Extra, reviewer's S1 sequence: clock +7 h (00:19:10 -> 07:19:11 GMT, after the tick of (f)), back key, 'Continue the checklist', the box at the top; 'Y' typed at the end of 'Dive Location:' (INVENTED: 'Invented Reef NineXY'), then the menu opened and closed (the focus left): the box gone, the band of 259 px above 'Diver:' [22,446] (as in 32). '1 / 34'.
- 39-S1-new-box-on-return.png: Extra S1: home key, clock +7 h (07:19:42 -> 14:19:43 GMT), back through the launcher (a return to the front, the run screen not opened again): a NEW box at the top, and UNDER it the earlier band is still there: the list from y 424, 'Diver:' at [22,704][548,792] (= 187 + 259 of band + 258 of box); an empty area of about 280 px between the box and 'Diver:'. '1 / 34'. Looks odd (two empty areas' worth of room), see the report.
- 40-S1-after-notnow.png: Extra S1: 'Not now' on that new box: the box AND the earlier band are gone; '1 / 34' then 'Diver:' at [22,187][548,275], the no-box place; 'Invented Reef NineXY' [22,506]. No band. Right.
- 41-x-box-scrolled-little.png: Extra (reviewer item 3), before: back key, 'Continue the checklist' (the box back), the list scrolled 120 px (less than the box's 259): 'Diver:' just out of the list's top, Date [22,436][449,524], Time [22,535], 'Dive Location:' 'Invented Reef NineXY' [22,645][548,733]. Box shown.
- 42-x-after-notnow-little.png: Extra (reviewer item 3): 'Not now' with the list scrolled 120 px: the box is gone and the list goes to its top: '1 / 34' then 'Diver:' [22,187][548,275] (the no-box place), Date [22,297], location [22,506]: no band. The rows moved up (Date 436 -> 297, 139 px = 259 of the box - 120 of the scroll), as the reviewer describes. Right.
- 43-200-box.png: Point 6, 200% (font_scale read back '2.0'): back key, 'Continue the checklist', the list scrolled to its top: the box drawn y about 201-783: sentence [44,217][532,564] on six lines, WHOLE ('...done again.' fully visible, no scroll bar seen); 'Go to the positive check' [121,580][532,668] on its own line, 'Not now' [374,679][532,767] under it: both whole, one under the other, plain dark bold text; the list from y 795: 'Diver:' [22,817][548,919], Date, Time cut by the bottom: 369 px of list under the box (about 60 % of the 999 px under the bar). Right (the reviewer's 'again' cut at its lower edge, seen in a test picture, is not seen on this device).
- 44-200-after-notnow-top.png: Point 6, 200%: 'Not now' with the list at its top: the box gone; '1 / 34' then 'Diver:' [22,212][548,314] directly under the counter (list from y 190: the same 22 px gap as at 100%); Date [22,336], Time [22,465], 'Dive Location:' 'Invented Reef NineXY' [22,589]. NO band. Right.
- 45-200-after-go.png: Point 6, 200%: back key, 'Continue the checklist', the box at the top of the list, 'Go to the positive check': the box gone; step 31 at the top of the list: tick [22,201][110,289], '31. Perform positive check. Check that cells maintain above 1.00' [121,201][427,572] on five lines, 'Not answered', 'Duration: 3 min, minimum.' [143,583][526,699], 'This is the default duration.' [143,710][526,825], 'Start timer' [143,836][353,924]: ON the screen, whole (240 px above the bottom of the list at 1164); the alert line from y 935 cut by the bottom edge. '1 / 34', step 31 'Not answered', its timer not started. Right.
- 46-200-after-go-back-top.png: Point 6, 200%: after 'Go', the list scrolled back up to its top: '1 / 34' then 'Diver:' [22,212][548,314] directly: NO band. Right.

## Point by point

### 4. A timer still alerts after the install over: right
- **The step.** Step 26 is the shortest timed step, at 60 s maximum. sidewinder.json gives the others as 3 min (default) and 5 min (minimum).
- **In the background** (pictures 16 and 17):
  - I touched "Start timer" at 03:10:09 UTC and pressed home at once.
  - The notification was posted:
    ```
    NotificationRecord(0x0b607be9: pkg=io.github.arnauddupuis.universalccrchecklist user=UserHandle{0} id=2000100026 tag=null importance=4 key=0|io.github.arnauddupuis.universalccrchecklist|2000100026|null|10120: Notification(channel=timer-end shortcut=null contentView=null vibrate=null sound=null defaults=0 flags=AUTO_CANCEL color=0x00000000 category=alarm vis=PRIVATE))
      uid=10120 userId=0
      opPkg=io.github.arnauddupuis.universalccrchecklist
      icon=Icon(typ=RESOURCE pkg=io.github.arnauddupuis.universalccrchecklist id=0x7f070067)
      flags=AUTO_CANCEL
      ...
      seen=true
      ...
            when=1796872270005/1796872270005
    ```
  - `android.title=String (End of a timer)`, `android.text=String (Step 26: 60 s reached.)`
  - The channel reads `mId='timer-end', mName=Timer alerts, ... mImportance=4 ... usage=USAGE_ALARM`.
  - It was posted at 03:11:10 UTC, 61 s after the start.
  - The shade shows "CCR Checklist • now" with the bell, then "End of a timer" and "Step 26: 60 s reached.".
- **With the screen asleep** (pictures 18 and 19):
  - I touched "Run again" at 03:11:47 UTC and sent KEYCODE_SLEEP at once.
  - `mWakefulness=Asleep` showed at 3 s and again at 70 s.
  - The notification was posted while asleep: `NotificationRecord(0x006b0934 … importance=4 … channel=timer-end … category=alarm`, `seen=false`, `when=1796872368003`. That is 03:12:48 UTC, 61 s after the start.
  - The texts were the same.
  - After WAKEUP and `wm dismiss-keyguard`, step 26 reads "Time reached: 1:00." with "Run again".
- Logs: 4-notif-timer1.log and 4-notif-timer2-asleep.log.

### 5. The box of the offer
- **How I set the clock:**
  - `settings put global auto_time 0`, then `cmd alarm set-time <now + 7 h>` (exit 0). Each time I pressed home before and came back through the launcher.
  - The five changes:
    - 03:13:30 → 10:13:31
    - 10:16:13 → 17:16:14
    - 17:18:03 → Fri 00:18:04
    - 00:19:10 → 07:19:11
    - 07:19:42 → 14:19:43 GMT
  - Logs: 7-clock-1.log to 7-clock-5.log.
- **When the clock was not needed.** After "Not now" or "Go", the back key and "Continue the checklist" showed the box again with no clock change. The last change was still more than 6 h before, and an answer is not a change.
- **No box before the change (20): right.** "Diver:" is at [22,187].
- **(a) The box (21): right.**
  - The sentence: "This checklist was last changed 6 h ago or more. The earlier ticks stay as they are. The positive check can be done again."
  - The buttons: "Go to the positive check" at [172,308][415,396] and "Not now" at [426,308][532,396].
  - **How the buttons look:** both are plain dark text on the blue, with no grey pill. They look like "Allow notifications" / "Not now" of the unit notice (pictures-8f15eed/08), and unlike pictures-560796d/32.
  - The box is drawn from about y 176 to 412. The list starts at y 424.
- **(b) "Not now" at the top (21 → 22): right.**
  - "Diver:" moves from [22,446][548,534] to [22,187][548,275], the same place as with no box (20).
  - No band is left.
- **(c) "Not now" far down, at step 17 (23 → 24): right.**
  - The ticks of steps 16 to 20 keep the same bounds: [22,457][110,545], [22,718][110,806], [22,864][110,952], [22,1009][110,1097] and [22,1155].
- **(d) "Go" from the top (25 → 26, 27): right.**
  - Step 31 comes to the top of the list. Its tick is at [22,176][110,264] and its text reads "31. Perform positive check. Check that cells maintain above 1.00".
  - "Start timer" is on the screen at [143,432][303,520].
  - Nothing changed: "0 / 34", "Not answered", and the timer not started.
  - Scrolled back up, "Diver:" is at [22,187], with no band.
  - Extra check (28): after "Go", a return to the front with +7 h showed **no** box. This is the D88 (c) rule.
- **(e) Typing, then leaving the field (29–35): right.**
  - I typed "X" in "Dive Location:". The box stayed, and the field stayed at [22,765][548,853] (30).
  - Opening the menu removed the focus and the box at once (31). After the menu closed, the field was still at [22,765][548,853] (32).
  - **The band above it is 259 px** (446 − 187), about 188 dp.
  - What scrolling does to the band:
    - A 150 px scroll moves everything up by 150. Pulled back down, the list's top keeps 109 px of band (34).
    - Scrolling past it removes the band for good: "Diver:" returns to [22,187] (35).
- **(f) A tick of step 1 (36 → 37): right.**
  - At the very top of the list step 1 is not on the screen, because the header fields fill it. I scrolled the least that shows it whole, about 756 px.
  - After the tick, step 1's tick [22,928][110,1016] and text [121,928][427,1084] are at the same place, now "Passed". The counter reads "1 / 34", and "Today's Dive Number:" is still at [22,565].
- **Extra checks:**
  - **The reviewer's S1 sequence (38–40):**
    - Typing, then leaving the field, gave the 259 px band.
    - A return to the front with +7 h brought a new box, with the old band still under it: "Diver:" at [22,704], about 280 px of empty space under the box. This is odd.
    - "Not now" then removed both. "Diver:" went to [22,187], with no band: right.
  - **The reviewer's item 3 (41–42):** "Not now" with the list scrolled 120 px. The list goes to its top: "Diver:" at [22,187], no band. Right.

### 6. At 200%: right
- `font_scale` was read back as "2.0". At the end it was set back to 1.0 and read back as "1.0".
- **The box (43):**
  - The sentence is whole on six lines.
  - "Go to the positive check" at [121,580][532,668] and "Not now" at [374,679][532,767] are one under the other. Both are whole and both are plain text.
  - The box takes y 201 to 783. 369 px of list are left below it.
- **"Not now" at the top (44):** "Diver:" is at [22,212][548,314], just under the counter, with no band.
- **"Go" (45, 46):**
  - Step 31's text takes five lines, [121,201][427,572].
  - "Start timer" at [143,836][353,924] is **on the screen** and whole.
  - Scrolled back up, "Diver:" is at [22,212], with no band.

### 7. The clock put back
- `settings put global auto_time 1`, read back as 1.
- `adb shell date` read "Fri Dec 11 14:22:07 GMT 2026" before. 20 s later it read "Thu Dec 10 03:22:31 GMT 2026", the same as the host UTC.

## WHAT STILL LOOKS WRONG, IN THE ORDER A DIVER WOULD MIND
1. **A band left by typing stays under a new box** (picture 39). The sequence: type in a header field with the box shown, leave the field, leave the app, and come back after the delay. The new box sits above an empty area of about 280 px, so the first field is at y 704. "Not now" removes both, and no band is left (40). Only "Not now" was tried after it, not "Go".
2. **A band of 259 px stays after typing at the top and leaving the field** (32). This is wanted, so that the field does not move, and scrolling takes it back. Until then it reads as blank space under the counter.
3. **At 200% the box takes about 60 % of the room under the bar** (43). It is the same as package 8; the list keeps 369 px.

## What I could not do, and why
- This device draws no on-screen keyboard. Text was typed with `adb shell input text`, and the focus was moved by opening the menu of the bar. The keyboard's "Done" and "Next" were not tried.
- `adb root` was not tried again; the clock was set with `cmd alarm set-time`, as in package 8.
- In (f), step 1 cannot be on the screen with the list at its very top, because the header fields fill it. I used the smallest scroll that shows it.
- "Go" was not tried after the S1 band (only "Not now"), and S1 was not tried at 200%. Point 5 (c) used step 17, not step 30 or later.

## Instance stopped
- `gmsaas instances stop 57d31682-ab3c-457c-bde1-58d914361f02` exited 0, with no output.
- `gmsaas instances list` after the stop:
  ```
  UUID                                  NAME             ADB SERIAL    STATE
  ------------------------------------  ---------------  ------------  --------
  d2e32707-e1b8-4ed2-9606-9593fe0f6a9c  demo-android-16  0.0.0.0       RECYCLED
  ```
- trip-dt-package-9 is no longer listed. demo-android-16 is not ours and was not touched.

## Checkout at the end
- `git status --short` of /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_b0d852c5-ad3-1 is empty. HEAD is still f996ac3d7488eb6b8d20966f9fc34cd277edc84b.
- The build added or updated only ignored paths: build/, .dart_tool/ and android/.gradle/.

## Scratch folder
/tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-9 (71M) holds:
- the package copy and gen/
- the logs 1-*, 2-*, 3-*, 4-*, 7-clock-1..5, 8-font-scale-1..2, 9-*
- 46 pictures and index.md
- instance.txt, the helper scripts and dumps/

## Questions for Arnaud
None.
