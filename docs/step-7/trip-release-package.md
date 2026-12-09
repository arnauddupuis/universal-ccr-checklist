# Release package of the trip build: built, read, installed on Genymotion Cloud (Android 16), 2026-12-09 (UTC)

**Result:** every step passed and nothing failed. The checklist files regenerate byte for byte the same as the ones in the checkout. The release build exits 0. The package has the expected identity, the expected permissions and no INTERNET permission. On the device it installs, starts, shows the disclaimer and then the home screen. It creates a unit, starts at 200 % text, and starts again after a force-stop with the unit still there. I ran no test, connected to no phone, did not call the advisor and changed no file of the checkout. The instance is stopped.

- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d
- **HEAD:** `f6c707e05b7c58fad67ff5ac3059f83995d4b929`. `git rev-parse --short HEAD` printed f6c707e.
- **`GIT_OPTIONAL_LOCKS=0 git status --short`:** empty at the start and empty at the end.
- **Scratch folder:** /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package/. It holds one log per command, `progress.md` (updated after each step), `instance.txt`, and two helpers: `ui.py` parses a uiautomator dump, `dump.sh` dumps the screen and takes a screenshot.

## 1. Regenerate the checklist files before the build (D70 (a))
- **Command:** `python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen`. These are the arguments of tools/check.sh:100, with the scratch folder as output.
  - Exit 0.
  - It printed "gen/app-texts.json: written from docs/content/app-texts.md", the same for cell-types.json and sidewinder.json.
- **Comparison:** `cmp` of each file against assets/checklists/ of the same name.
  - app-texts.json: exit 0.
  - cell-types.json: exit 0.
  - sidewinder.json: exit 0.
  - The two folders hold the same three names: nothing is missing and nothing is extra.
- **sha256** (the same on both sides, and the same again inside the package):

| File | sha256 |
|---|---|
| app-texts.json | 1ffa7f8604ebe9f3c538a6dabfc4a0d93e9b2971d3d32e2e9e846fb60ebd51b2 |
| cell-types.json | 9eb6994cfea7bdcb77039006d89accaa98782a66bc92066ba2272b0d955da600 |
| sidewinder.json | de711a71b08b1760cfc62339c6e124dc40febe89c7819caec4c0da054694b4dd |

- **Logs:** `1-generate.log`, `1-cmp.log`.

## 2. The build
- **Before the build:** only idle Gradle and Kotlin daemons were running. No flutter_tools or gradlew client was running.
- **Command:** `/home/arnaud/Local_Installs/flutter/bin/flutter build apk --release`. Exit 0.
- **Last lines:**
  - "Font asset "MaterialIcons-Regular.otf" was tree-shaken, reducing it from 1645184 to 3672 bytes (99.8% reduction)."
  - "Running Gradle task 'assembleRelease'... 47.5s"
  - "✓ Built build/app/outputs/flutter-apk/app-release.apk (69.3MB)"
- **Package:** build/app/outputs/flutter-apk/app-release.apk
  - Size: 69254563 bytes.
  - sha256: `16af0dbeaa2ac1cc82079f2b03a39ce0927dbab92d5501461f87004aebfa427e`
- **`aapt2 dump badging`** (build-tools 36.0.0, exit 0) matches the expected values (io.github.arnauddupuis.universalccrchecklist, "CCR Checklist", minSdk 34, targetSdk 36):
  - "package: name='io.github.arnauddupuis.universalccrchecklist' versionCode='1' versionName='1.0.0' platformBuildVersionName='17' platformBuildVersionCode='37' compileSdkVersion='37'"
  - "minSdkVersion:'34'"
  - "targetSdkVersion:'36'"
  - "application-label:'CCR Checklist'"
  - "launchable-activity: name='io.github.arnauddupuis.universalccrchecklist.MainActivity'"
  - "native-code: 'arm64-v8a' 'armeabi-v7a' 'x86_64'"
- **The signing key** (`apksigner verify --verbose --print-certs`, exit 0):
  - "Verified using v2 scheme (APK Signature Scheme v2): true". v1, v3 and v4 are false.
  - "Number of signers: 1"
  - "Signer #1 certificate DN: C=US, O=Android, CN=Android Debug"
  - "Signer #1 certificate SHA-256 digest: a95198205ad999f7f152e50013bcd07cbb1efb7cbac7ed6619cf1293dfdbd6c2"
  - "Signer #1 certificate SHA-1 digest: 93485c6346dc4cd8ff7416ffe60450aba45c5cfd"
  - RSA, 2048 bits.
- **It is this machine's debug key.** `keytool -list -v -keystore ~/.android/debug.keystore` prints the same SHA256 (A9:51:98:…:D6:C2) for alias androiddebugkey, Owner "C=US, O=Android, CN=Android Debug", valid until 2056.
  - This matches android/app/build.gradle.kts:40, `signingConfig = signingConfigs.getByName("debug")`.
  - `keytool -printcert -jarfile` says "Not a signed jar file" because there is no v1 signature.
  - As the brief says, a later build signed with the release key will not install over this one.

## 3. Permissions and merged manifest
- **`aapt2 dump permissions app-release.apk`** (exit 0) prints every permission:
```
package: io.github.arnauddupuis.universalccrchecklist
uses-permission: name='android.permission.RECEIVE_BOOT_COMPLETED'
uses-permission: name='android.permission.SCHEDULE_EXACT_ALARM'
uses-permission: name='android.permission.VIBRATE'
uses-permission: name='android.permission.POST_NOTIFICATIONS'
permission: io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION
uses-permission: name='io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'
```
- **There is no android.permission.INTERNET.** INTERNET is declared only in android/app/src/debug/ and android/app/src/profile/AndroidManifest.xml, not in main.
- **Where each permission comes from**, per the merger blame report (build/app/intermediates/manifest_merge_blame_file/release/processReleaseMainManifest/manifest-merger-blame-release-report.txt):

| Permission | Source |
|---|---|
| RECEIVE_BOOT_COMPLETED | android/app/src/main/AndroidManifest.xml:6 |
| SCHEDULE_EXACT_ALARM | android/app/src/main/AndroidManifest.xml:15 |
| VIBRATE | [:flutter_local_notifications] manifest, line 7 |
| POST_NOTIFICATIONS | [:flutter_local_notifications] manifest, line 8 |
| DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION (declared and used) | [androidx.core:core:1.19.0] manifest, lines 22–26 |

  This is what the plan expects, plus the androidx.core permission, which M2 already had.
- **Compared with docs/step-7/m2-release-package.txt (M2, a364111):**
  - **Permissions:** M2 had only the DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION pair. Added since: RECEIVE_BOOT_COMPLETED, SCHEDULE_EXACT_ALARM, VIBRATE and POST_NOTIFICATIONS. Removed: nothing.
  - **Package size:** 55548426 → 69254563 bytes.
  - **Assets:**
    - cell-types.json: 15109 → 16855 bytes.
    - sidewinder.json: 31366 → 31160 bytes.
    - app-texts.json: 3277, unchanged.
    - universal-ccr-checklist-1.schema.json: 46888 → 47276 bytes.
  - **libsqlite3.so:** the same three sizes.
- **Components in the merged manifest** (copy at `<scratch>/3-merged-AndroidManifest.xml`):
  - Activity MainActivity, exported (it is the launcher).
  - Receiver com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver, exported="false".
  - Receiver com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver, exported="false". Its intent-filter lists BOOT_COMPLETED, MY_PACKAGE_REPLACED, QUICKBOOT_POWERON and com.htc.intent.action.QUICKBOOT_POWERON.
  - Provider androidx.startup.InitializationProvider, exported="false". It runs ProcessLifecycleInitializer and ProfileInstallerInitializer.
  - Receiver androidx.profileinstaller.ProfileInstallReceiver, exported="true" with android:permission="android.permission.DUMP", from [androidx.profileinstaller:profileinstaller:1.3.1].
  - There is no service.
  - There is a `<queries>` entry for the PROCESS_TEXT intent.
- **`unzip -l app-release.apk | grep -E "libsqlite3|assets/checklists|schema.json"`** (exit 0):
```
  1749952  lib/arm64-v8a/libsqlite3.so
  1735120  lib/armeabi-v7a/libsqlite3.so
  1726728  lib/x86_64/libsqlite3.so
     3277  assets/flutter_assets/assets/checklists/app-texts.json
    16855  assets/flutter_assets/assets/checklists/cell-types.json
    31160  assets/flutter_assets/assets/checklists/sidewinder.json
    47276  assets/flutter_assets/assets/format/universal-ccr-checklist-1.schema.json
```

## 4. On the device
- **Prerequisites:**
  - `which gmsaas` gave /home/arnaud/.local/bin/gmsaas.
  - `gmsaas doctor` gave exit 0: "Authentication OK. Android SDK OK."
  - `gmsaas instances list` before the start listed only demo-android-16 (RECYCLED). It is not ours and I did not touch it.
- **Start:** `gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb trip-dt-package --max-run-duration 60` gave exit 0.
  - UUID: **22b8c776-0bb1-474b-8128-caec3accdc32**.
  - `gmsaas instances get` showed ONLINE.
  - The brief gave no maximum run duration, so I used the skill's default of 60 minutes.
- **Connection:** `gmsaas instances adbconnect` gave `localhost:40745`, and `adb devices` listed it as "device".
- **Device facts:**
  - Android 16 (`ro.build.version.release`), with sys.boot_completed 1.
  - 570x1230 pixels at density 220.
  - ABI arm64-v8a.
- **Preparation:** `wm dismiss-keyguard` and `svc power stayon true` both gave exit 0.
- **Install:** `adb install app-release.apk` gave exit 0: "Performing Streamed Install / Success". Play Protect verification passed ("VERIFICATION_ALLOW").
- **First start:** `am start -W -n io.github.arnauddupuis.universalccrchecklist/.MainActivity` gave exit 0: "Status: ok, LaunchState: COLD, TotalTime: 427".
  - After 15 s, `pidof` printed 5610.
  - `adb logcat -d` (7398 lines, `4a-logcat.log`) has no "FATAL EXCEPTION" and no "E/flutter": the grep gave exit 1.
  - Of the app's own lines, the only flutter line is "I flutter : … Using the Impeller rendering backend (OpenGLES)".
  - The errors of pid 5610 are from the emulator's graphics stack and the platform:
    - "Not starting debugger since process cannot load the jdwp agent"
    - "ashmem: Pinning is deprecated"
    - "HWUI: Device claims wide gamut support, cannot find matching config"
    - "vndksupport: Could not load vulkan.vbox86.so"
- **Screenshot `4a-first-start.png`** is the disclaimer:
  - "Universal CCR Checklist"
  - "The application does not replace the manufacturer's procedures or proper rebreather training."
  - A box "Do not show anymore"
  - The button "Accept"
- **Accept:** a uiautomator dump gave Accept at bounds [22,352][548,418]. `input tap 285 385` gave exit 0.
- **The home screen on a new install** (`4c-home.png`, `4c-home.xml`) shows, in order:
  - "CCR Checklist", and a Settings icon
  - "Your units"
  - "No unit yet."
  - "Add a unit"
  - "Checklists of the application"
  - "Sidewinder"
  - "Draft, not validated: do not use it for a dive"
  - "Predive Checklist", with "Checklist" under it
  - The Sidewinder is listed with the draft notice.
- **Settings** (`4d-settings.png`, `4d-settings-2.png`, `-3.png`, `-4.png`) has these sections:
  - "Your name": a Name field, "Optional".
  - "Your units": "No unit yet.", "Add a unit".
  - "Theme": "Same as the phone" (selected), "Light", "Dark".
  - "Metric or Imperial": "Metric", "Imperial", "Not chosen yet.", and "In this version every pressure is typed and shown in bar, also in Imperial: the Imperial setting only changes depths to feet and weights to pounds (lb). PO2 is always in bar."
  - "Language": "Same as the phone (English)", English, Français, Español, Deutsch, Polski. Español, Deutsch and Polski each carry a note that no human diver has reviewed the translation, for example "Esta traducción no ha sido revisada por un buceador humano."
  - "Levels of the cell types".
  - "Cell age reminders": "The application sends a notification when a cell nears one of its age limits. Notifications are turned on or off in the settings of Android; without them, the warnings stay on the home screen."
- **Create a unit** (`4e-add-unit.png`): I went back from Settings and tapped "Add a unit".
  - The form shows "Model": Sidewinder (selected), with the draft notice. Then a Name field, "Number of cells" "3 cells", and "Create the unit".
  - I typed "Smoke unit" and tapped "Create the unit".
  - The unit screen (`4f-after-create.png`) shows:
    - "Smoke unit", "Sidewinder", "3 cells", and the draft notice
    - "Checklists": "Start Predive Checklist on Smoke unit", "Past checklists"
    - "Cells": "Cell 1: not entered" / "Enter cell 1", and the same for cells 2 and 3
    - "Correct the unit", "Archive the unit"
  - I started no checklist and entered no cell.
- **200 % text:**
  - `settings put system font_scale 2.0` gave exit 0 and read back as 2.0.
  - `am force-stop`, then `am start -W` gave exit 0, COLD, 583 ms. `pidof` printed 6728.
  - The disclaimer showed again (`4g-font2-home.png`), because the box had not been ticked.
  - Accept was tapped at [22,492][548,558].
  - The home screen at 200 % (`4g-font2-home-after-accept.png`) shows the Smoke unit card ("Smoke unit / Sidewinder / Default unit / draft notice / Cell 1..3: not entered"), "Start Predive Checklist", "Add a unit" and "Checklists of the application". Nothing looked clipped on this screen.
  - The logcat has no FATAL and no E/flutter.
  - `font_scale` was put back to 1.0, exit 0, read back as 1.0.
- **Restart after force-stop:**
  - `am force-stop` gave exit 0, and `pidof` then gave exit 1 (no process).
  - `am start -W` gave exit 0, COLD, 327 ms. After 15 s, `pidof` printed 6893.
  - The disclaimer showed (`4h-restart-disclaimer.png`) and was accepted.
  - The home screen (`4h-restart-home.png`) lists "Smoke unit … Default unit", so the database of the first start was opened again.
  - The logcat (`4h-logcat.log`) has no FATAL and no E/flutter.
- **Permission state at the end:**
  - `dumpsys package` shows "android.permission.POST_NOTIFICATIONS: granted=false".
  - `appops get … SCHEDULE_EXACT_ALARM` printed "No operations. Default mode: default".
  - No permission dialog appeared on any screen I visited.
- `svc power stayon false` was set before the stop.

## 5. The package kept
- **Copy:** /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package/universal-ccr-checklist-trip-f6c707e.apk
  - 69254563 bytes.
  - sha256 `16af0dbeaa2ac1cc82079f2b03a39ce0927dbab92d5501461f87004aebfa427e`, identical to build/app/outputs/flutter-apk/app-release.apk.
  - Signed (v2 only) by "C=US, O=Android, CN=Android Debug", certificate SHA-256 a95198205ad999f7f152e50013bcd07cbb1efb7cbac7ed6619cf1293dfdbd6c2. That is ~/.android/debug.keystore, alias androiddebugkey.
- **build/app/outputs:** not deleted. It also holds an app-debug.apk from the tester before me.

## Instance stopped
- `gmsaas instances stop 22b8c776-0bb1-474b-8128-caec3accdc32` gave exit 0.
- `gmsaas instances list` after the stop:
```
UUID                                  NAME             ADB SERIAL    STATE
------------------------------------  ---------------  ------------  --------
d2e32707-e1b8-4ed2-9606-9593fe0f6a9c  demo-android-16  0.0.0.0       RECYCLED
```
- Only demo-android-16 is left, and it is not ours: I did not touch it.
- The previous tester's instance, ce7b1642…, is not listed.

## What failed or looked worth noting
- **Nothing failed.**
- **The disclaimer comes back at every cold start** unless "Do not show anymore" is ticked. That is the box's purpose as the screen presents it; I did not tick it.
- **POST_NOTIFICATIONS was still not granted at the end.** No screen I visited asked for it, and I did not reach a step that might.
- **The emulator's graphics errors** (vbox86 vulkan, wide gamut) belong to the cloud device, not to the application.

## Not done, and why
- No test was run on the package. The brief forbids it.
- No checklist was started and no cell was entered. This was a smoke test.
- Nothing was connected to a phone.
- "Do not show anymore" was not ticked.
- I asked for no notification permission.

## Untracked or ignored paths written by the build
- build/ (including build/app/outputs/flutter-apk/app-release.apk and its .sha1)
- .dart_tool/
- android/.gradle/
- The android local files (local.properties, gradlew and others, already present)
- `GIT_OPTIONAL_LOCKS=0 git status --short` at the end is empty.

## TO TELL ARNAUD WHEN HE INSTALLS IT
- **What to install:** /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-package/universal-ccr-checklist-trip-f6c707e.apk
  - sha256 16af0dbe…427e.
  - versionName 1.0.0, versionCode 1.
  - It runs on Android 14 (API 34) or later, built for Android 16 (target 36). It carries arm64 code, which the Pixel 8a needs.
- **How it installs:** by hand, with `adb install` or as a file opened on the phone. It is signed with this machine's debug key, not a release key.
  - A later build signed with another key will not install over it. It would have to be uninstalled first, and that deletes the units and the history.
- **First screen:** the disclaimer, "The application does not replace the manufacturer's procedures or proper rebreather training.", with a box "Do not show anymore" and "Accept". Without the box ticked, it shows again at every start.
- **Then the home screen:**
  - "No unit yet."
  - "Add a unit"
  - "Checklists of the application": Sidewinder, marked "Draft, not validated: do not use it for a dive".
- **Creating a unit:** "Add a unit" asks for the model (Sidewinder) and a name. The number of cells shows as "3 cells". Then "Create the unit".
  - The unit screen offers "Start Predive Checklist on …", "Past checklists", and "Enter cell 1/2/3". Each cell shows "not entered" until it is entered.
- **Settings has two choices still unset on a new install:**
  - Metric or Imperial: "Not chosen yet". Pressures are always in bar.
  - The language defaults to the phone's.
- **Notifications:** the cell age reminders need notifications turned on in Android's settings. On this install POST_NOTIFICATIONS was not granted, and no prompt appeared on the screens I visited.
- **The application needs no network.** The package has no INTERNET permission.

## Questions for Arnaud
none
