# Trip package 3: build b6e6fab, install on a cloud device, pictures of steps 20 to 27

**Result:** I built the package from b6e6fab and looked at it on a cloud device. The mushroom valve check is now **step 22** and the breathing hose positive and negative pressure test is **step 23**, one right after the other. Steps 24 and 25 now hold R30 and R31. The total is still 34 steps. The regenerated checklist files match the checked-in ones byte for byte. The build exits 0. The permissions are the same list as package 2, with **no android.permission.INTERNET**. The signing certificate is the same debug key. The instance I started is stopped.

I did not use the advisor tool. Every value I typed is invented.

## Checkout
- Folder: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_d4b0e4cd-6f9-1
- `git rev-parse --short HEAD`: `b6e6fab` (full: b6e6fab864528e6e7e268e08bc714f2e72573436)
- `git status --short`: empty before, and empty at the end.
- The ignored paths include `build/`, which this build refreshed. No tracked file was changed.

## 1. Checklist files regenerated before the build (D70 (a))
- `python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen`: exit 0. It wrote `app-texts.json`, `cell-types.json` and `sidewinder.json`.
- `cmp` with the file of the same name in `assets/checklists/`:
  - `cmp app-texts.json`: exit 0
  - `cmp cell-types.json`: exit 0
  - `cmp sidewinder.json`: exit 0
  - No file exists only in `assets/checklists/`.
- Where R34 sits in the generated `sidewinder.json` (`lists[0].sections[0].rows`):

| Index | Row | Kind |
|---|---|---|
| 20 | R28 | step |
| 21 | R29 | step |
| 22 | R33 | step, "Inspect mouthpiece, and perform mushroom valve check" |
| 23 | **R34** | step, "Perform breathing hose positive and negative pressure test…" |
| 24 | R30 | step |
| 25 | R31 | step |
| 26 | R32 | note |
| 27 | R35 | step |
| 28 | R36 | note |
| 29 | R38 | step |

## 2. Build and package
**`flutter build apk --release`** (/home/arnaud/Local_Installs/flutter/bin/flutter): exit 0. Last lines:
```
Running Gradle task 'assembleRelease'...                           60.2s
✓ Built build/app/outputs/flutter-apk/app-release.apk (69.3MB)
```
- Size of `build/app/outputs/flutter-apk/app-release.apk`: 69270955 bytes.
- sha256: `c52a853e3f80998e24b86e365f7aef77ff6c94b88ea67e52f13e1d6b137f82c8`

**`aapt2 dump badging`** (build-tools 36.0.0): exit 0.
```
package: name='io.github.arnauddupuis.universalccrchecklist' versionCode='1' versionName='1.0.0' platformBuildVersionName='17' platformBuildVersionCode='37' compileSdkVersion='37' compileSdkVersionCodename='17'
minSdkVersion:'34'
targetSdkVersion:'36'
application-label:'CCR Checklist'
```

**`aapt2 dump permissions`:** exit 0. It is the same list as docs/step-7/trip-release-package-2.md, with no difference and no android.permission.INTERNET.
```
package: io.github.arnauddupuis.universalccrchecklist
uses-permission: name='android.permission.RECEIVE_BOOT_COMPLETED'
uses-permission: name='android.permission.SCHEDULE_EXACT_ALARM'
uses-permission: name='android.permission.VIBRATE'
uses-permission: name='android.permission.POST_NOTIFICATIONS'
permission: io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION
uses-permission: name='io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'
```

**`apksigner verify --print-certs`:** exit 0. The Java warnings about restricted native access are left out below. The SHA-256 digest is the same as in package 2.
```
Signer #1 certificate DN: C=US, O=Android, CN=Android Debug
Signer #1 certificate SHA-256 digest: a95198205ad999f7f152e50013bcd07cbb1efb7cbac7ed6619cf1293dfdbd6c2
Signer #1 certificate SHA-1 digest: 93485c6346dc4cd8ff7416ffe60450aba45c5cfd
Signer #1 certificate MD5 digest: a3a25cf6634b3467d7c220a2df179c26
```

**Copy of the package:** /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-3/universal-ccr-checklist-trip-b6e6fab.apk
- Size: 69270955 bytes
- sha256: `c52a853e3f80998e24b86e365f7aef77ff6c94b88ea67e52f13e1d6b137f82c8`

## 3. On the device
**Device commands:**
- `gmsaas doctor`: exit 0 ("Authentication OK. Android SDK OK.").
- `gmsaas instances list` before the start: only `d2e32707-… demo-android-16 RECYCLED`, which is not ours and which I did not touch.
- `gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb trip-dt-package-3 --max-run-duration 90`: exit 0.
  - Instance `8fbee904-fb38-4385-abff-5768da4d26a2`, listed ONLINE.
- `gmsaas instances adbconnect`: exit 0, serial `localhost:38967`. `adb devices` shows it as "device".
- `wm dismiss-keyguard`: exit 0. `svc power stayon true`: exit 0.
- Screen: font_scale 1.0, 570x1230.
- `adb install`: Success. Launch: exit 0.

**What I did in the app:**
1. Accepted the disclaimer.
2. Added a Sidewinder unit named "Invented Package Three Unit".
3. Entered three galvanic cells with the installation date 2026-11-12. No manufacture date.
   - My first tap missed the date field, so cells 1 and 2 were saved without a date at first.
   - I added the date through "Correct the cell". All three cells show "Installed 2026-11-12".
4. Started the Predive Checklist from the unit screen and chose Metric.
5. Typed one reading in air: 10.4 mV in cell 1.
6. Scrolled to steps 19 to 28 and took the pictures.
7. Cancelled the run from the bar menu (three dots, "Cancel the checklist", confirm). The home screen came back with the run gone.

**Steps 20 to 27 as the device shows them** (pictures 05 to 08; every step is "Not answered"; the counter reads 0 / 34):
- 20. "Inspect and lube counterlung o-rings, mount counterlung"
- 21. "Attach towers, secure with plastic clip, attach top boltsnaps to harness"
- 22. "Inspect mouthpiece, and perform mushroom valve check"
- 23. "Perform breathing hose positive and negative pressure test to ensure that loop hoses are not damaged"
- 24. "Inspect and lube loop o-rings. Install loop to towers (verify EXHALE goes to RIGHT tower, and bayonets are closed)"
- 25. "Mount O2, properly route hose and 1st stage. Leave tank off."
- Between 25 and 26, the note without a number: "This pre‐dive check should be done after your unit has been assembled, your scrubber canister filled, lungs attached, all fittings/hoses checked & secure, etc. It should be done prior to entering the water."
- 26. "Perform negative check on air (should hold .18/.19)"
  - Under it: "Duration: 60 s, maximum.", "Start timer", the grey box about notifications, then "(Longer is not necessary and will damage the diaphragm.)"
- 27. "Ensure that counterlung is properly positioned and not twisted or restricted in any way"

Step 19 is "Install heads with proper tower alignments". Step 28 starts "Connect diluent/bailout cylinder to rebreather. Verify that the cylinder is full: ____ bar. …".

## Picture index
Folder: /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-3/ (the full index is in index.md there). I looked at each picture before writing its line.
- 01-disclaimer.png: the disclaimer with "Do not show anymore" and "Accept". Nothing looks wrong.
- 02-cell1-filled.png: the correction form of cell 1: Position 1, Galvanic cell, manufacture date empty, installation date 2026-11-12. Nothing looks wrong.
- 03-run-top.png: the top of the run.
  - Bar "Predive Checklist" with Back and the three dots, counter "0 / 34".
  - Header: Diver, Date 2026-12-09, Time 15:46, Dive Location (Optional), Planned Depth (m), Planned Set Point (bar), Today's Dive Number.
  - Same as package 2.
- 04-ws-air-one-reading.png: the worksheet in air with one reading typed.
  - Step 4 "Not answered". Cell 1's field shows "10.4 mV", readable, then "Required", "/ .21: —", "Actual:", "%:", and cell 1's Info at full width.
  - Cell 2's empty field has the focus.
  - Same layout as package 2.
- 05-steps-19-24.png: steps 19 to 23 whole and the start of step 24. Steps 22 and 23 are in a row.
- 06-steps-23-27.png: steps 23, 24 and 25, the note R32, then step 26.
- 07-steps-26-27.png: the end of the note, step 26 with its timer and notifications box, the line "(Longer is not necessary…)", and the start of step 27.
- 08-steps-26-28.png: step 27 whole and the start of step 28. The counter still reads 0 / 34.
- 09-menu.png: the bar menu with "Abort / Do not dive" and "Cancel the checklist".
- 10-cancel-dialog.png: the dialog "Cancel this checklist?" / "It is deleted and is not recorded."
- 11-after-cancel.png: the home screen with the invented unit. The run is gone.

## Anything that looks wrong
Nothing about the change.
- The order on the device is R33, R34, R30, R31, then the note R32, then R35. This is the order of the generated sheet.
  - Because R34 moved, the note R32 now comes right after step 25 (R31). On the old device it came just before the breathing hose test.
  - The task says every other row keeps its place. Whether the note should now come after R31 is for the main session to check against Arnaud's request.
- Picture 10: when the menu opened, the list jumped back up to the worksheet. Cell 2's field still had the focus, so the list scrolled to show it. This is the same kind of jump the package 2 report noted (D73 (b)). It is not caused by the moved row.
- Known small points: "Required" still shows under a field that holds a value. Cell ages read "0 months" because the invented installation date is less than a month ago.

## 4. Instance stopped
- `gmsaas instances stop 8fbee904-fb38-4385-abff-5768da4d26a2`: exit 0.
- `gmsaas instances list` afterwards: exit 0.
```
UUID                                  NAME             ADB SERIAL    STATE
------------------------------------  ---------------  ------------  --------
d2e32707-e1b8-4ed2-9606-9593fe0f6a9c  demo-android-16  0.0.0.0       RECYCLED
```
trip-dt-package-3 is gone. demo-android-16 is not ours and was not touched. No local device was started.

## Files written
- In the checkout: only the build output under the ignored `build/` folder. No untracked or tracked change.
- Under /tmp: only /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package-3/.
  - The logs (1-*, 2-*, 3-*, 5-*), gen/, dumps/, the helpers copied and adapted from dt-trip-package-2, index.md, instance.txt, the pictures, and the APK copy.

## Questions for Arnaud
none
