# Step 5 research: build, test, delivery and parallel development

Date of the research: 2026-12-02. Scope: how the application is built, tested and delivered, and how several agents can develop it at the same time. Nothing here is a decision: each subject ends with one recommendation for the plan.

## How to read this document

- Every claim has a source: a URL with an exact quote, or a command with its output.
- Quotes are written as `> "quote" — URL`. A script checked each of them against the downloaded page (see the last point of this list).
- The pages were downloaded on 2026-12-02 into `pages/` next to this file (`<name>.raw` and `<name>.txt`). `pages/urls1.txt` to `urls4.txt` list them.
- `F` stands for `/home/arnaud/Local_Installs/flutter/bin/flutter` and `D` for `/home/arnaud/Local_Installs/flutter/bin/dart`.
- The commands ran in a scratch project, `create/sample_app` (and `create/build_app` for the Android builds), next to this file. Nothing was written in the repository. No Genymotion device was started. The Flutter and Gradle tools wrote to their usual caches outside the scratch folder (`~/.pub-cache`, `~/.gradle`); the Gradle daemon was stopped at the end (`./gradlew --stop`: "1 Daemon stopped").
- Verification of the quotes: `scripts/check_quotes.py` takes every line of the form `> "quote" — URL` and searches the quote (whitespace and typographic quotes normalised; parts separated by `…` checked one by one) in the downloaded copy of that URL. Last output, in `quote_check.txt`: "130 quote parts found, 0 problems". `scripts/check_inline.py` does the same for the quotes inside paragraphs, against all pages and local sources. The two Android build logs are `create/build_a.log` and `create/build_app/build_b_full.log`.
- This document says nothing about rebreathers, cells or thresholds. Where a value of that kind is needed, it is a question for Arnaud.

## 0. Facts about this machine that the plan must know

Found while researching. They are not in REQUIREMENTS.md or HANDOFF.md.

**0.1 Two Android SDKs and two `adb` versions.** Flutter uses `/home/arnaud/Android/Sdk`; `gmsaas` is configured with another SDK.

```
$ F doctor -v
[✓] Android toolchain - develop for Android devices (Android SDK version 36.0.0)
    • Android SDK at /home/arnaud/Android/Sdk
    • Platform android-37.0, build-tools 36.0.0
    • Java version OpenJDK Runtime Environment (build 25.0.4.1+-16960414-b635.79)
$ ls /home/arnaud/Android/Sdk/platforms
android-36  android-37.0
$ gmsaas config list
android-sdk-path=/home/arnaud/Local_Installs/Android
$ /home/arnaud/Local_Installs/Android/platform-tools/adb version
Android Debug Bridge version 1.0.41
Version 30.0.0-6374843
$ /home/arnaud/Android/Sdk/platform-tools/adb version
Android Debug Bridge version 1.0.41
Version 37.0.1-15733141
```

The Genymotion skill asks for one `adb` (`.claude/skills/genymotion/SKILL.md`, "After the device is connected"): "The Android tooling must use the same `adb` as `gmsaas`, the one of the Android SDK configured in `gmsaas`: another `adb` version restarts the ADB server and drops the connections." `adb` is not on PATH (`which adb` finds nothing). Whether these two versions really restart each other's server was not tested (no device was started).

**0.2 The local branch is 27 commits ahead of the remote.**

```
$ git status -sb
## main...origin/main [ahead 27]
```

This matters for agent worktrees (section 7): by default they start from the remote branch.

**0.3 The Genymotion Desktop licence ends in two days.**

```
$ /home/arnaud/Local_Installs/genymotion/gmtool license info
License Type             : Business
Expires on               : December 4, 2026 19:49:50
$ /home/arnaud/Local_Installs/genymotion/gmtool admin list
      Off |  127.0.0.1:6554 |ffc119cc-3f09-460d-96af-9af60e69eacb| universal-ccr-dev-device
```

`gmtool` is not on PATH (it is in `/home/arnaud/Local_Installs/genymotion/`). `gmsaas` is on PATH, version 1.16.0.

**0.4 Tools that are missing.** `lcov` and `genhtml` are not installed (`which lcov genhtml` finds nothing). `jq` and `xvfb-run` are installed.

**0.5 The skill caps a parallel run at 5 cloud devices by default** (`references/configuration.md`: `GENYMOTION_MAX_INSTANCES` / `maxInstances`, default `5`; "`--count` above `GENYMOTION_MAX_INSTANCES` is refused"). REQUIREMENTS.md ("Tooling") allows up to 10. The cap is a setting.

---

## 1. Project setup today

### 1.1 What `flutter create` produces with Flutter 3.50.1

Command: `F create --org com.example --project-name sample_app --platforms android,ios sample_app` ("Wrote 75 files"). Read from the generated files:

| Item | Value | File |
|---|---|---|
| Android Gradle Plugin | 9.3.1 | `android/settings.gradle.kts`: `id("com.android.application") version "9.3.1" apply false` |
| Kotlin | 2.4.20 | same file: `id("org.jetbrains.kotlin.android") version "2.4.20" apply false` |
| Gradle | 9.5.0 | `android/gradle/wrapper/gradle-wrapper.properties`: `gradle-9.5.0-all.zip` |
| Java level | 17 | `android/app/build.gradle.kts`: `JavaVersion.VERSION_17`, `JvmTarget.JVM_17` |
| compileSdk | 36 | `compileSdk = flutter.compileSdkVersion` |
| minSdk | 24 | `minSdk = flutter.minSdkVersion` |
| targetSdk | 36 | `targetSdk = flutter.targetSdkVersion` |
| NDK | 28.2.13676358 | `ndkVersion = flutter.ndkVersion` |
| Dart SDK constraint | `^3.14.0` | `pubspec.yaml` |
| Lints | `flutter_lints: ^6.0.0` | `pubspec.yaml`, `analysis_options.yaml` (`include: package:flutter_lints/flutter.yaml`) |
| Material widgets | package `material_ui: ^1.1.0` | `pubspec.yaml`; `lib/main.dart` imports `package:material_ui/material_ui.dart` |
| Release signing | debug keys, with a TODO | `signingConfig = signingConfigs.getByName("debug")` |

The numbers behind the `flutter.*` names come from the SDK:

```
$ grep -n -E "compileSdkVersion|minSdkVersion|targetSdkVersion|ndkVersion" \
    /home/arnaud/Local_Installs/flutter/packages/flutter_tools/gradle/src/main/kotlin/FlutterExtension.kt
23:    val compileSdkVersion: Int = 36
26:    val minSdkVersion: Int = 24
34:    val targetSdkVersion: Int = 36
42:    val ndkVersion: String = "28.2.13676358"
```

New in this Flutter version: the Material widgets are in a separate package.

> "New projects created with flutter create depend on the material_ui package, which provides the Material widgets and their localizations." — https://docs.flutter.dev/ui/internationalization

### 1.2 Setting minSdk 34

Replace the variable by a number in `android/app/build.gradle.kts`: `minSdk = 34`. The Flutter documentation allows it:

> "If you are using a plugin or feature that requires a higher minSdk than Flutter's default, you can manually set it to a higher version number (for example, minSdk = 24)." — https://docs.flutter.dev/deployment/android

> "If you want to prevent automatic updates to these versions when upgrading Flutter, you can replace the default variables with specific integer values." — https://docs.flutter.dev/deployment/android

Checked with a build (`create/build_app`, `minSdk = 34`, `F build apk --debug`, then `aapt2 dump badging` from build-tools 36.0.0):

```
package: name='com.example.sample_app' versionCode='1' versionName='1.0.0' ... compileSdkVersion='37'
minSdkVersion:'34'
targetSdkVersion:'36'
```

### 1.3 Creating the project inside this repository

Tested in an empty copy of the layout (a folder named `universal-ccr-checklist` with an empty `.gitignore`, a `README.md` and a `LICENSE`):

```
$ F create --no-pub --platforms android .
The name should consist of lowercase words separated by underscores, "like_this". ...
$ F create --no-pub --platforms android --org org.example.diving --project-name universal_ccr_checklist .
Your application code is in ./lib/main.dart.
$ wc -c < .gitignore ; head -1 README.md ; cat LICENSE
0
# existing readme
lic
$ grep -E "applicationId|namespace" android/app/build.gradle.kts
    namespace = "org.example.diving.universal_ccr_checklist"
        applicationId = "org.example.diving.universal_ccr_checklist"
```

So: the folder name is not a valid package name and `--project-name` is required; existing files are kept; **the empty `.gitignore` of the repository stays empty**, so the ignore rules of the template (`.dart_tool/`, `/build/`, `/coverage/`, `/android/app/release`…) have to be added by hand. The application ID is `<org>.<project name>`.

A platform can be added later with one command: `F create --platforms linux .` added the `linux/` folder to the existing sample without touching the rest. The Linux target is useful here only as a place to run integration tests without a device (section 4.2).

### 1.4 Application ID: what must be decided

> "Once you upload your app to the Play Store, you cannot change the Application ID." — https://docs.flutter.dev/deployment/android

> "Important: Once you publish your app, you should never change the application ID. If you change the application ID, Google Play Store treats the upload as a completely different app." — https://developer.android.com/build/configure-app-module

> "It must have at least two segments (one or more dots)." … "Each segment must start with a letter." … "All characters must be alphanumeric or an underscore [a-zA-Z0-9_]." — https://developer.android.com/build/configure-app-module

> "Keep the application ID the same as the namespace." — https://developer.android.com/build/configure-app-module

`flutter create --help` says about `--org`: "This string is used in Java package names and as prefix in the iOS bundle identifier." So the choice also names the future iOS application. To decide before the first upload: the reverse domain (`--org`), the project name, and the name shown under the icon (`android:label`, "Edit the android:label in the application tag to reflect the final name of the app" — same Flutter page).

### 1.5 Apache 2.0 files

The repository already has `LICENSE` with the Apache 2.0 text (`head -3 LICENSE`: "Apache License / Version 2.0, January 2004"). What the licence itself asks:

> "To apply the Apache License to your work, attach the following boilerplate notice, with the fields enclosed by brackets "[]" replaced with your own identifying information." — https://www.apache.org/licenses/LICENSE-2.0

> "If the Work includes a "NOTICE" text file as part of its distribution, then any Derivative Works that You distribute must include a readable copy of the attribution notices contained within such NOTICE file" — https://www.apache.org/licenses/LICENSE-2.0

The boilerplate begins with "Copyright [yyyy] [name of copyright owner]". A `NOTICE` file is not required by the text; it is only propagated when one exists. Who the copyright owner is, and whether each source file gets the header, is for Arnaud.

### 1.6 Licences of the dependencies

Flutter collects them at build time and can show them with no extra package.

> "The flutter tool will automatically collect the contents of all the LICENSE files found at the root of each package into a single NOTICES file (or its compressed variant, NOTICES.Z) in the default asset bundle." — https://api.flutter.dev/flutter/foundation/LicenseRegistry-class.html

> "Displays a LicensePage, which shows licenses for software used by the application." — https://api.flutter.dev/flutter/material/showLicensePage.html

> "The licenses shown on the LicensePage are those returned by the LicenseRegistry API, which can be used to add more licenses to the list." — https://api.flutter.dev/flutter/material/showLicensePage.html

> "The AboutDialog shown by showAboutDialog includes a button that calls showLicensePage." — https://api.flutter.dev/flutter/material/showLicensePage.html

Checked: a widget test in the sample taps a button that calls `showLicensePage(context: context)` and finds a `LicensePage` ("licence page opens and lists packages", passed).

### Recommendation 1

Create the project at the root of the repository with `F create --org <to decide> --project-name <to decide> --platforms android,linux .` (Linux only as a test target for agents, section 4.2), then: set `minSdk = 34`, set `compileSdk = 37` (needed by the notification plugin, section 3), fill `.gitignore` from the template, keep the existing `LICENSE`, and show the dependency licences with `showLicensePage` from the "About" screen. Reason: every step was run today on this machine and works; the application ID is the only part that cannot be changed later, so it is decided with Arnaud before the first upload.

---

## 2. Internationalisation (en, fr, es, de, pl)

### 2.1 The official approach: gen-l10n with ARB files

> "By default, Flutter only provides US English localizations. To add support for other languages, configure your MaterialApp (or CupertinoApp) with localization delegates and the locales your app supports." — https://docs.flutter.dev/ui/internationalization

Setup from the same page: `flutter pub add flutter_localizations:"{sdk: flutter}" intl:any`, `generate: true` in the `flutter:` section of `pubspec.yaml`, an `l10n.yaml` (`arb-dir: lib/l10n`, `template-arb-file: app_en.arb`, `output-localization-file: app_localizations.dart`), one `app_<locale>.arb` per language. "Now, run flutter pub get or flutter run and code generation takes place automatically."

**A trap in Flutter 3.50.** The generated delegate list is wrong for the new `material_ui` package:

> "gen-l10n also generates an AppLocalizations.localizationsDelegates list, but in Flutter 3.50 it still populates that list with the deprecated delegates from flutter_localizations instead of material_ui." — https://docs.flutter.dev/ui/internationalization

> "English still works because MaterialApp falls back to its English-only default delegate, but non-English locales fail at runtime. Until flutter/flutter#191072 is resolved, build the list yourself from AppLocalizations.delegate and GlobalMaterialLocalizations.delegates, as in the preceding example." — https://docs.flutter.dev/ui/internationalization

> "Don't import package:flutter_localizations/flutter_localizations.dart alongside package:material_ui/material_ui.dart or package:cupertino_ui/cupertino_ui.dart without show or hide." — https://docs.flutter.dev/ui/internationalization

The issue was closed on 2026-11-23, five days after the installed Flutter was built (2026-11-18): `curl https://api.github.com/repos/flutter/flutter/issues/191072` returns `"gen-l10n should support Standalone UI packages" | closed | closed_at 2026-11-23T22:01:50Z`. Checked on this machine: the file generated by `F gen-l10n` still has `import 'package:flutter_localizations/flutter_localizations.dart';` and `GlobalMaterialLocalizations.delegate` in its list. The workaround of the documentation works: the sample builds its list as `[AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates]`, with `header: "// ignore_for_file: deprecated_member_use"` in `l10n.yaml`, and a widget test in Polish passes.

Other observations from the run:

- The generated Dart files are written into `lib/l10n/` (next to the ARB files), so they are part of the source tree and of the coverage report (section 4.5).
- `nullable-getter: false` removes the `!` after `AppLocalizations.of(context)` ("If this value is false, then a null check is performed on the returned value" — same page).
- `untranslated-messages-file` lists what is missing, per language. With one key present only in English, the file contained `"de": ["onlyEnglish"], "es": [...], "fr": [...], "pl": [...]`. After the key was removed from the English file and `F gen-l10n` run again, the file contained `{}` (`jq 'length' untranslated.json` prints `0`). A check script can therefore fail when this file is not empty. The file must be in a folder that exists (`build/untranslated.json` failed with "PathNotFoundException" before the first build).

### 2.2 Plurals

> "Different languages have different ways to pluralize words. The syntax also supports specifying how a word should be pluralized." … "Only the more general messageOther field is required." — https://docs.flutter.dev/ui/internationalization

The syntax of that page is `{countPlaceholder, plural, =0{message0} =1{message1} =2{message2} few{messageFew} many{messageMany} other{messageOther}}`. Polish needs four forms. From the Unicode plural rules chart (https://www.unicode.org/cldr/charts/latest/supplemental/language_plural_rules.html), row "Polish pl cardinal": `one` for 1, `few` for "2~4, 22~24, 32~34…", `many` for "0, 5~19, 100…". Checked with a Polish ARB that has `one`, `few`, `many`, `other`:

```
pl nItems(0) = brak elementow     pl nItems(5) = 5 elementow    pl nItems(22) = 22 elementy
pl nItems(1) = 1 element          pl nItems(12) = 12 elementow  pl nItems(25) = 25 elementow
pl nItems(2) = 2 elementy
```

(The sample strings have no Polish accents on purpose; they are test data, not translations.)

### 2.3 Dates as YYYY-MM-DD

> "Explicit Pattern Syntax: Formats can also be specified with a pattern string. This can be used for formats that don't have a skeleton available, but these will not adapt to different locales." — https://pub.dev/documentation/intl/latest/intl/DateFormat-class.html

That is the behaviour wanted here: `DateFormat('yyyy-MM-dd')` gives the same text in every language, while the locale formats differ. Output of the test, for 2 December 2026 (`intl` 0.20.3):

| Locale | `DateFormat('yyyy-MM-dd', locale)` | `DateFormat.yMd(locale)` |
|---|---|---|
| en | 2026-12-02 | 12/2/2026 |
| fr | 2026-12-02 | 02/12/2026 |
| es | 2026-12-02 | 2/12/2026 |
| de | 2026-12-02 | 2.12.2026 |
| pl | 2026-12-02 | 2.12.2026 |

**The Material date picker does not follow YYYY-MM-DD.** A widget test opened `showDatePicker` in text-entry mode in each language and printed what the field shows and accepts (`material_ui` 1.12.0):

| Locale | Text in the field | Hint | `parseCompactDate("2026-12-02")` |
|---|---|---|---|
| en | 12/2/2026 | mm/dd/yyyy | null |
| fr | 02/12/2026 | jj/mm/aaaa | null |
| es | 2/12/2026 | dd/mm/aaaa | null |
| de | 2.12.2026 | tt.mm.jjjj | null |
| pl | 2.12.2026 | dd.mm.rrrr | null |

So the typed-date field of the standard picker shows and reads the regional format, and refuses "2026-12-02". The date of a checklist is editable (REQUIREMENTS.md, "Checklists"), so the plan needs either the picker limited to its calendar (`DatePickerEntryMode.calendarOnly` exists in `material_ui/lib/src/date.dart`) with the chosen date printed by our own formatter, or a date field of our own. (How the import reads an ambiguous hand-written date is a separate rule of REQUIREMENTS.md, "Import of a manual checklist".)

### 2.4 Decimal separators: a real risk for typed values

> "Numbers, including those that represent currency values, are displayed very differently in different locales. The gen-l10n tool uses the NumberFormat class in the intl package to format numbers based on the locale and the desired format." — https://docs.flutter.dev/ui/internationalization

Output of the test (`NumberFormat.decimalPatternDigits(locale, decimalDigits: 2)` for display, `NumberFormat.decimalPattern(locale).tryParse(text)` for reading):

| Locale | 0.9 shown as | 1234.5 shown as | parse "0,9" | parse "0.9" |
|---|---|---|---|---|
| en | 0.90 | 1,234.50 | **9.0** | 0.9 |
| fr | 0,90 | 1 234,50 | 0.9 | null |
| es | 0,90 | 1.234,50 | 0.9 | **9.0** |
| de | 0,90 | 1.234,50 | 0.9 | **9.0** |
| pl | 0,90 | 1 234,50 | 0.9 | null |

The locale-aware parser of `intl` treats the other separator as a thousands separator and drops it: "0.9" typed with the application in German or Spanish is read as 9.0, and "0,9" typed in English is read as 9.0, without any error. For an application where the diver types voltages and pressures, the plan must not use this parser for input.

### 2.5 Translating the content of checklist definitions

Not found in the Flutter documentation: gen-l10n covers the strings of the interface, which are known at build time. Checklist definitions are data: users create them, import them and export them (REQUIREMENTS.md, "Data" and "Backup and sharing"), so their text cannot live in ARB files. Two ways exist, and this is design reasoning, not a sourced fact:

1. Each text of a definition (title, section, question, note, warning) is a map from language code to string, with English mandatory and used when a language is missing. The shipped definitions carry five languages; a definition made by a user carries one.
2. Each text of a shipped definition is a key into the ARB files. This only works for shipped definitions, and exported files would not carry their text.

REQUIREMENTS.md already says who translates the Symbios checklist ("we translate the English checklist ourselves into every language, Spanish included"). Who checks the Spanish, German and Polish text of safety content is not written anywhere.

### Recommendation 2

Use gen-l10n with one ARB file per language for the interface, with the manual delegate list and `untranslated-messages-file` as a failing check; print dates with the fixed pattern `yyyy-MM-dd` and do not use the text entry of the Material date picker; keep the translations of checklist content inside the definition data (way 1), with a test that every shipped definition has the five languages; and read typed numbers with a parser of our own that accepts both "." and "," as the decimal separator and refuses anything else. Reason: the first three are the documented approach and were run today; the date and number points are needed because the tables above show the standard date field refusing YYYY-MM-DD and the standard number parser turning 0.9 into 9.0 silently.

---

## 3. Notifications, reminders and keeping the screen on

### 3.1 The notification permission (Android 13 and later, so every supported device)

> "Android 13 (API level 33) and higher supports a runtime permission for sending non-exempt (including Foreground Services (FGS)) notifications from an app: POST_NOTIFICATIONS." — https://developer.android.com/develop/ui/views/notifications/notification-permission

> "If a user installs your app on a device that runs Android 13 or higher, your app's notifications are off by default. Your app must wait to send notifications until after you request the new permission and the user grants that permission to your app." — https://developer.android.com/develop/ui/views/notifications/notification-permission

> "If your app targets Android 13 or higher, your app has complete control over when the permission dialog is displayed. Use this opportunity to explain to users why the app needs this permission, encouraging them to grant it." — https://developer.android.com/develop/ui/views/notifications/notification-permission

> "If the user selects the don't allow option, your app can't send notifications unless it qualifies for an exemption." — https://developer.android.com/develop/ui/views/notifications/notification-permission

The same page gives the commands to set the permission state in a test: `adb shell pm revoke PACKAGE_NAME android.permission.POST_NOTIFICATIONS` and `adb shell pm grant PACKAGE_NAME android.permission.POST_NOTIFICATIONS`.

Consequence for the plan: a refused permission is a normal state. The warning on the home screen and during the checklist (REQUIREMENTS.md, "Checklists", "Utility") cannot depend on it.

### 3.2 Exact alarms are restricted; inexact ones need no permission

> "SCHEDULE_EXACT_ALARM, the permission introduced in Android 12 for apps to schedule exact alarms, is no longer being pre-granted to most newly installed apps targeting Android 13 and higher (will be set to denied by default)." — https://developer.android.com/about/versions/14/changes/schedule-exact-alarms

> "Calendar or alarm clock apps need to send calendar reminders, wake-up alarms, or alerts when the app is no longer running. These apps can request the USE_EXACT_ALARM normal permission." — https://developer.android.com/about/versions/14/changes/schedule-exact-alarms

> "developers are strongly encouraged to evaluate their use cases and determine if exact alarms still make sense for their use cases." — https://developer.android.com/about/versions/14/changes/schedule-exact-alarms

> "Note: Most apps can schedule tasks and events using inexact alarms. If your app's core functionality depends on a precisely-timed alarm—such as for an alarm clock app or a calendar app—then it's OK to use an exact alarm instead." — https://developer.android.com/develop/background-work/services/alarms/schedule

> "On Android 12 (API level 31) and higher, the system invokes the alarm within one hour of the supplied trigger time, unless any battery-saving restrictions are in effect such as battery saver or Doze." — https://developer.android.com/develop/background-work/services/alarms/schedule

A reminder that a part reaches an age limit on a given day does not need the minute: an inexact alarm fits, and needs no special permission.

### 3.3 After a reboot

> "By default, all alarms are canceled when a device shuts down." — https://developer.android.com/develop/background-work/services/alarms/schedule

> "Set the RECEIVE_BOOT_COMPLETED permission in your application's manifest. This allows your app to receive the ACTION_BOOT_COMPLETED that is broadcast after the system finishes booting (this only works if the app has already been launched by the user at least once)" — https://developer.android.com/develop/background-work/services/alarms/schedule

### 3.4 `flutter_local_notifications` (23.0.4, published 2026-11-23, platforms: android, ios, linux, macos, web, windows — pub.dev API)

> "Note: the plugin requires Flutter SDK 3.44.0 at a minimum." — https://pub.dev/packages/flutter_local_notifications

> "The plugin also requires that the compileSdk in your application's Gradle file is set to 37 at a minimum:" — https://pub.dev/packages/flutter_local_notifications

> "Developers will need to update their application's Gradle file to enable desugaring even if they don't use scheduled notifications." — https://pub.dev/packages/flutter_local_notifications

> "Since version 16 onwards, the plugin will now only specify the bare minimum and these POST_NOTIFICATIONS and VIBRATE permissions." — https://pub.dev/packages/flutter_local_notifications

> "<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>: this is required so the plugin can known when the device is rebooted. This is required so that the plugin can reschedule notifications upon a reboot" — https://pub.dev/packages/flutter_local_notifications

> "On Android, the androidScheduleMode is used to determine the precision on when the notification would be delivered." — https://pub.dev/packages/flutter_local_notifications

> "Some Android OEMs have their own customised Android OS that can prevent applications from running in the background. Consequently, scheduled notifications may not work when the application is in the background on certain devices (e.g. by Xiaomi, Huawei)." — https://pub.dev/packages/flutter_local_notifications

The schedule modes (https://pub.dev/documentation/flutter_local_notifications/latest/flutter_local_notifications/AndroidScheduleMode.html):

> "inexactAllowWhileIdle → const AndroidScheduleMode Used to specify that the notification should be scheduled to be shown at at roughly specified time and will execute whilst device is in low-power idle mode." — https://pub.dev/documentation/flutter_local_notifications/latest/flutter_local_notifications/AndroidScheduleMode.html

The permission is requested with `requestNotificationsPermission()` of the Android implementation (README, "Requesting permissions on Android 13 or higher"). Scheduling uses `zonedSchedule` with a `TZDateTime` of the `timezone` package (0.11.2); "The timezone package doesn't provide a way to obtain the current time zone on the device", and the README names `flutter_timezone` (5.1.1) for that.

**The need for compileSdk 37 was verified by two builds** of the sample with `flutter_local_notifications 23.0.4`, `wakelock_plus 1.8.2`, `workmanager 0.10.10`, `timezone 0.11.2` and `minSdk = 34`:

- Build A, `compileSdk = flutter.compileSdkVersion` (36): `BUILD FAILED`, with "Dependency 'androidx.core:core:1.19.0' requires libraries and applications that depend on it to compile against version 37 or later of the Android APIs. :app is currently compiled against android-36."
- Build B, `compileSdk = 37`, `isCoreLibraryDesugaringEnabled = true` and `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")`: `✓ Built build/app/outputs/flutter-apk/app-debug.apk`, with `compileSdkVersion='37'`, `minSdkVersion:'34'`, `targetSdkVersion:'36'`.

The platform `android-37.0` is installed on this machine (0.1). The application still targets and is tested on API 36; compiling against 37 does not change that ("updating a library or application's compileSdk … can be done separately from updating targetSdk", text of the Gradle error).

Which of the four plugins brings `androidx.core 1.19.0` was not separated. For the notification plugin alone, the changelog says: 23.0.0 "[Android] Breaking change bumped compileSdk to 37 and updated readme to mention this", and 21.0.0 "[Android] Breaking change bumped compileSdk to 36" (https://pub.dev/packages/flutter_local_notifications/changelog). The last release before 23.0.0 is 22.3.3; it is the alternative if compiling against 37 is not wanted.

### 3.5 `workmanager` (0.10.10, published 2026-09-07)

> "Execute Dart code in the background, even when your app is closed. A Flutter wrapper around Android's WorkManager, iOS Background Tasks, and macOS NSBackgroundActivityScheduler" — https://pub.dev/packages/workmanager

> "Note: The minimum repeat interval that can be defined is 15 minutes (same as the JobScheduler API)." — https://developer.android.com/develop/background-work/background-tasks/persistent/getting-started/define-work

> "Scheduled work is stored in an internally managed SQLite database and WorkManager takes care of ensuring that this work persists and is rescheduled across device reboots." — https://developer.android.com/develop/background-work/background-tasks/persistent

What it costs, seen in build B:

- Flutter prints: "WARNING: Your app uses the following plugins that apply Kotlin Gradle Plugin (KGP): workmanager_android / Future versions of Flutter will fail to build if your app uses plugins that apply KGP."
- The built APK asks for more permissions than the template: `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_SHORT_SERVICE`, `WAKE_LOCK`, `ACCESS_NETWORK_STATE`, `RECEIVE_BOOT_COMPLETED` (plus `VIBRATE` and `POST_NOTIFICATIONS` from the notification plugin; `INTERNET` comes from the debug build). Which plugin adds which was not separated.
- On iOS the system decides when the work runs: "iOS completely controls when Background Fetch runs (typically once per day based on user app usage patterns)." (https://docs.page/fluttercommunity/flutter_workmanager/quickstart)
- Android 16 tightened background job quotas: "This change impacts tasks scheduled using WorkManager, JobScheduler, and DownloadManager." (https://developer.android.com/about/versions/16/behavior-changes-all)

### 3.6 Keeping the screen on

The platform way:

> "To keep the device's screen on, set the FLAG_KEEP_SCREEN_ON flag in your activity. This flag may only be set in an activity, never in a service or other app component." — https://developer.android.com/develop/background-work/background-tasks/awake/screen-on

> "If an app with the FLAG_KEEP_SCREEN_ON flag goes into the background, the system allows the screen to turn off normally. You don't need to explicitly clear the flag in this case." — https://developer.android.com/develop/background-work/background-tasks/awake/screen-on

The plugin `wakelock_plus` (1.8.2, published 2026-10-22; Android, iOS and four more platforms):

> "The wakelock_plus plugin does not require any special permissions on any platform :)" — https://pub.dev/packages/wakelock_plus

> "This is because it only enables the screen wakelock and not any partial (CPU) wakelocks that would keep the app alive in the background." — https://pub.dev/packages/wakelock_plus

Its requirements ("Android API Level 24 (Nougat) or higher", "Android Gradle Plugin >=8.12.1", "Kotlin 2.2.0 or higher", "iOS 13.0 or higher") are met by the template. It built in build B. Calling the Android flag ourselves would need a platform channel written once per platform (section 8).

### Recommendation 3

Schedule the end-of-life reminders with `flutter_local_notifications`, as inexact notifications (`inexactAllowWhileIdle`), computed from the dates the application already stores; declare `RECEIVE_BOOT_COMPLETED` and the plugin's boot receiver; re-create all pending reminders at every start of the application and at every change of a cell or of a limit; ask for the notification permission at the moment the user first records a cell, with an explanation; do not add `workmanager` in the first version; keep the screen on with `wakelock_plus`, only while a checklist is running. Reason: the dates are known in advance, so no background code has to run; inexact alarms need no special permission while exact ones are denied by default on Android 14 and later; the reboot and the manufacturer restrictions are covered by re-scheduling at start and by the in-app warnings, which never depend on the notification; `workmanager` adds permissions, a build warning and an iOS limitation for no gain here.

---

## 4. Testing

### 4.1 The three levels

> "Generally speaking, a well-tested app has many unit and widget tests, tracked by code coverage, plus enough integration tests to cover all the important use cases." — https://docs.flutter.dev/testing/overview

> "Building and registering the host portion of a plugin is part of the Flutter application build process, so plugins only work when your code is running in your application, such as with flutter run or when running integration tests. When running Dart unit tests or widget tests, the host code isn't available." — https://docs.flutter.dev/testing/plugins-in-tests

> "In most cases, the best approach is to wrap plugin calls in your own API, and provide a way of mocking your own API in tests." — https://docs.flutter.dev/testing/plugins-in-tests

So notifications, the screen lock, the camera and the text recognition are reached through interfaces of our own: unit and widget tests use fakes, integration tests on a device use the real plugins.

### 4.2 Integration tests on a device

> "Use the flutter drive command to run tests on a physical device or emulator." … "Use flutter_test APIs to write tests in a style similar to widget tests." — https://docs.flutter.dev/testing/integration-tests

Setup from that page: `flutter pub add "dev:integration_test:{sdk: flutter}"`, tests in `integration_test/`, `IntegrationTestWidgetsFlutterBinding.ensureInitialized();` ("This singleton service executes tests on a physical device"), run with `flutter test integration_test/app_test.dart`.

From the tool itself (`F test --help` and the source of the command):

- `-d, --device-id   Target device id or name (prefixes allowed).` The ids are those listed by `F devices`; for a Genymotion device this should be the ADB serial (`localhost:15555`), which was not checked because no device was started.
- `-j, --concurrency … This will be ignored when running integration tests.` One invocation drives one device, one test file after the other.
- `--total-shards` / `--shard-index`: "Tests can be sharded … allowing you to split up your test suites and run them separately."
- Unit and integration tests cannot share a command. Run in the sample: `F test test integration_test` → "Integration tests and unit tests cannot be run in a single invocation. Use separate invocations of `flutter test` to run integration tests and unit tests."
- `[json]  A machine-readable format` and `--file-reporter` ("json:reports/tests.json") give a result file per run.

Checked without an Android device: the sample's integration test ran on the Linux desktop target under a virtual display, `xvfb-run -a F test integration_test -d linux --coverage --coverage-path coverage/lcov.integration.info` → "All tests passed!", exit 0. The same command also passed in `create/build_app`, where the four plugins of section 3 are installed ("✓ Built build/linux/x64/debug/bundle/sample_app", "All tests passed!"): they do not prevent the Linux build. That test does not call the plugins, so how each plugin behaves on Linux is not known. This gives agents a way to run the flows that need no Android plugin without any device. It does not replace the tests on API 36.

### 4.3 Running them against Genymotion over ADB

**Cloud (`gmsaas`), from the skill** (`SKILL.md` and `references/parallel-reference.md`):

- `gmsaas doctor` "must exit 0 before any `gmsaas instances start`".
- One device: `gmsaas instances start <recipe_uuid> <name> --max-run-duration <minutes>`, poll `gmsaas instances get` until `ONLINE`, `gmsaas instances adbconnect <instance_uuid>`, then use the serial it prints. The Android 16 recipe of this project is `dba512d7-021a-4f18-8fe5-38d4548dbcfb` (REQUIREMENTS.md, "Tooling").
- Several devices: `.claude/skills/genymotion/scripts/fanout.sh start --count N --recipe <uuid>` prints one JSON object with `run_id`, `adb` and, per instance, `serial` (`localhost:15555`, `localhost:15556`…) and `status`; "only `ONLINE` instances are usable"; "Always finish with `fanout.sh stop --run <run_id>`, also when the tests fail." The script must be called from the project directory: "the script reads `.genymotion.json` and keeps its run records under the directory it is called from".
- Unattended agents need the settings in the environment or in `.genymotion.json` (`platform`, `saasRecipe`, `maxInstances`…), otherwise the skill stops with its configuration message (`references/configuration.md`).

**Local (`gmtool`), from `references/gmtool-reference.md`:** `gmtool admin start "universal-ccr-dev-device"`, check with `gmtool admin list --running`; "With Genymotion Desktop, ADB connects automatically when a device starts." For several local devices the skill says "Two or three devices is a reasonable ceiling on a developer laptop" and marks this as not verified.

**Then, per device:** `F test integration_test -d <serial>`.

**Several devices in parallel.** Flutter has no option for it (see `--concurrency` above); it is one `F test integration_test -d <serial>` process per device, each with its own shard or its own list of files. Not verified: whether two such processes can run at the same time from one checkout, since both build into the same `build/` folder. If they cannot, each runner gets its own worktree (section 7).

### 4.4 Golden tests

> "Asserts that a Finder, Future<ui.Image>, or ui.Image matches the golden image file identified by key, with an optional version number." — https://api.flutter.dev/flutter/flutter_test/matchesGoldenFile.html

> "The master golden image files that are tested against can be created or updated by running flutter test --update-goldens on the test." — https://api.flutter.dev/flutter/flutter_test/matchesGoldenFile.html

They run in `F test`, with no device. Packages seen on pub.dev: `alchemist` 0.15.0 (published 2026-11-17) and `golden_toolkit` 0.15.0 (published 2023-02-21, declared Dart SDK `>=2.18.4 <3.0.0`). Their documentation was not read and neither was tried.

### 4.5 Coverage and the 85% gate

`F test --coverage` writes `coverage/lcov.info` (`--coverage-path … (defaults to "coverage/lcov.info")`). It contains one `DA:<line>,<hits>` record per line, and `LF`/`LH` totals per file. Since `lcov` is not installed, a 20-line `awk` script computes the percentage and sets the exit code (`scripts/coverage_gate.sh` next to this file: minimum, exclusion pattern, one or several lcov files). Output on the sample:

```
$ coverage_gate.sh 85 '' coverage/lcov.info
coverage: 81 of 111 lines = 72.97% (minimum 85%)          exit=1
$ coverage_gate.sh 85 '^lib/l10n/' coverage/lcov.info
coverage: 15 of 20 lines = 75.00% (minimum 85%)           exit=1
$ coverage_gate.sh 70 '^lib/l10n/' coverage/lcov.info coverage/lcov.integration.info
coverage: 15 of 20 lines = 75.00% (minimum 70%)           exit=0
```

Three things the plan must handle:

1. **A file that no test loads is not in the report at all.** Added `lib/untested.dart`, imported nowhere; after `F test --coverage`, `grep -c untested coverage/lcov.info` gives `0`. Untested files therefore raise the percentage instead of lowering it. A second small script, `scripts/coverage_missing.sh`, compares the files under `lib/` with the `SF:` records and fails when one is absent; on the sample it printed "not in the coverage report: lib/untested.dart" and exited 1. A Dart file with no executable line would also be absent from the report; that case was not tried.
2. **Generated code is counted.** The five generated localisation files are 91 of the 111 lines of the sample. What to exclude (generated localisations, generated database or JSON code if a generator is chosen) changes the number, so it is decided once and written in the script.
3. **Integration tests can produce coverage, and it can be merged.** The command accepts `--coverage` for integration tests (in `packages/flutter_tools/lib/src/commands/test.dart` the collector is created whenever the flag is set, with no test on the kind of run), and the Linux run above wrote `coverage/lcov.integration.info` with the same structure. The built-in merge is `--merge-coverage`: "Whether to merge coverage data with "coverage/lcov.base.info". … (Requires lcov.)"; the script above merges without `lcov`. Not verified: the same on an Android device.

### 4.6 Accessibility checks in `flutter_test`

> "Test your app using Flutter's Accessibility Guideline API. This API checks if your app's UI meets Flutter's accessibility recommendations. These cover recommendations for text contrast, target size, and target labels." — https://docs.flutter.dev/ui/accessibility/accessibility-testing

The four guidelines of that page — `androidTapTargetGuideline` ("minimum size of 48 by 48 pixels"), `iOSTapTargetGuideline` ("44 by 44"), `labeledTapTargetGuideline`, `textContrastGuideline` — passed on the sample screen in Polish. The size is a parameter: `packages/flutter_test/lib/src/accessibility.dart` defines `const MinimumTapTargetGuideline({required this.size, required this.link})`, so a project guideline with a larger minimum for wet hands can be written (the class is marked `@visibleForTesting`). The value itself belongs to the UI research.

### 4.7 Giving an image to the application in a test (import feature)

**What Genymotion documents.** Media injection is a widget of the device window.

> "With this widget, you can select your host webcams, microphones, videos, images or audio files as the device camera and audio input source." — https://docs.genymotion.com/features/media_injection/

- Desktop tab: "In the Media files box, click OPEN MEDIA FOLDER", "Copy your media files to the opened folder. The files you added should appear in the Media files box." The folder on Linux is `$HOME/.Genymobile/Genymotion/media`.
- SaaS tab: "In the drop-down list, select Custom media", "Drag'n drop your media file, or click Browse to browse your host machine folders", "Your media file will then be displayed, or played if it is a video, in the device camera".
- SaaS changelog, June 4, 2026: "New dedicated media injection widget to manage camera & mic permissions, pick hardware sources, and inject custom/default media with live preview." (https://docs.genymotion.com/changelog/saas/changelog/)
- Desktop changelog: "Android camera inputs are persistent after reboot of virtual devices." and "High-Resolution Camera Injection (720p): Now available with updated Android images (version 12.0 and above)." (https://docs.genymotion.com/changelog/desktop/3_x/)
- Desktop needs a paid licence for the camera: "A paid license is required to use the Android camera with Genymotion Desktop." (https://support.genymotion.com/hc/en-us/articles/13276482202653-Why-is-Camera-unavailable-with-Genymotion-Desktop). This machine has a Business licence (0.3).

**What the skill says.** Nothing: `grep -rn -i -E "media|inject" .claude/skills/genymotion/` finds only the `camera` option of the web player ("Webcam forwarding to device").

**No command-line way was found.** The `gmsaas` reference of the skill, the `gmtool` reference, and the Genymotion Shell page (https://docs.genymotion.com/tools/desktop/genyshell/: battery, gps, rotation, android, diskio, network, phone, sensors) have no command for it. A user asked for it in 2023 (https://github.com/orgs/Genymobile/discussions/66, "Add support for setting Media Injection files using gmtool/Java API"); the answer then was "the team will think about a way to inject an image via cmd line" and "for now I have no workaround for you". Nothing newer was found.

**Other ways to hand a file to the application** (design reasoning; none was run on a device):

- Bundle some of the scans as test assets and call the recognition code directly from an integration test on the device. This tests the recognition and the matching, not the camera screen.
- Push a file to the device with `adb push` (or `gmtool device push -n <device> <source> <destination>`) and pick it in the gallery. `image_picker` (1.2.4): "On Android 13 and above this package uses the Android Photo Picker" (https://pub.dev/packages/image_picker); the picker is a system screen, outside the Flutter widget tree, so the test needs a tool that drives native screens. `patrol` (4.12.0, published 2026-11-24) is one: "builds on top of flutter_test and integration_test to make it easy to control the native UI from Dart test code. It must be used together with patrol_cli." (https://pub.dev/packages/patrol). Not tried.
- A point for the design of the feature, from the `image_picker` page: "When under high memory pressure the Android system may kill the MainActivity of the application using the image_picker" while the camera or picker is open, and the result must then be fetched with `retrieveLostData()`.

### Recommendation 4

Three levels, each with its own command and exit code: (1) unit and widget tests on the host with `F test --coverage`, including the accessibility guidelines and a few golden images, gated at 85% by a script that also fails when a file of `lib/` is missing from the report; (2) integration tests on the Linux target under `xvfb-run` for agents, where no plugin is needed; (3) integration tests on API 36 Genymotion Cloud devices started with `fanout.sh`, one `F test integration_test -d <serial>` per device, run by one agent only, which always stops the run. For the import, test the recognition on the device with the confirmed scans as assets, and keep one camera test with media injection whose set-up may be manual until a command-line way exists. Reason: levels 1 and 2 need no device, so every agent can run them in its own worktree in parallel; level 3 is slow and billed, so it runs once per integration; and the documentation offers no automated media injection today.

---

## 5. Static analysis and quality gates

- **Lints.** `flutter_lints` 6.0.0 is the current version (pub.dev API: published 2025-05-27; it depends on `lints`, now 6.1.0). The template already uses it. "This package contains a recommended set of lints for Flutter apps, packages, and plugins to encourage good coding practices." (https://pub.dev/packages/flutter_lints). A stricter public set exists: `very_good_analysis` 11.1.0 (published 2026-12-01, Dart `^3.14.0`); its content was not read.
- **Analysis.** `F analyze` treats infos and warnings as fatal by default (`--[no-]fatal-infos … (defaults to on)`, `--[no-]fatal-warnings … (defaults to on)`); `D analyze` has `--fatal-infos` off by default. On the sample: "No issues found!", exit 0.
- **Format.** `D format --output=none --set-exit-if-changed lib test` ("Return exit code 1 if there are any formatting changes"). On the sample, with one file not formatted: "Changed test/widget_test.dart", exit 1.
- **Translations.** `untranslated-messages-file` (section 2.1).
- **Tests and coverage.** `F test --coverage`, then the coverage script (section 4.5).

A single script chains them and stops at the first failure. This one was run in the sample (`create/sample_app/tools/check.sh`):

```bash
#!/bin/bash
# tools/check.sh — prints PASS or FAIL, exit code 0 or 1
set -euo pipefail
F=/home/arnaud/Local_Installs/flutter/bin/flutter
D=/home/arnaud/Local_Installs/flutter/bin/dart
trap 'echo "FAIL: $BASH_COMMAND"' ERR
"$F" pub get > /dev/null
"$F" gen-l10n > /dev/null
test "$(jq 'length' untranslated.json)" = "0"           # every string exists in the five languages
"$D" format --output=none --set-exit-if-changed lib test integration_test
"$F" analyze
mkdir -p build
"$F" test --coverage --file-reporter json:build/test-report.json
tools/coverage_missing.sh lib '^lib/l10n/app_localizations' coverage/lcov.info
tools/coverage_gate.sh "${MIN_COVERAGE:-85}" '^lib/l10n/app_localizations' coverage/lcov.info
echo PASS
```

Its last line and exit code in four situations:

| Situation | Last line | Exit |
|---|---|---|
| one test file not formatted | `FAIL: "$D" format --output=none --set-exit-if-changed lib test integration_test` | 1 |
| a file of `lib/` loaded by no test | `FAIL: tools/coverage_missing.sh lib '^lib/l10n/app_localizations' coverage/lcov.info` | 1 |
| coverage at 75% | `FAIL: tools/coverage_gate.sh "${MIN_COVERAGE:-85}" '^lib/l10n/app_localizations' coverage/lcov.info` | 1 |
| same, with `MIN_COVERAGE=70` | `PASS` | 0 |

`build/test-report.json` was written by the `--file-reporter` option (9305 bytes, one JSON event per line).

### Recommendation 5

Keep `flutter_lints` 6.0.0 as the base, decide any extra rule before the first line of application code, and make `tools/check.sh` the only definition of "passes": format, translations complete, `flutter analyze` with fatal infos, all host tests, coverage at or above 85%. Agents and the main session run the same script; nobody reports "done" without its output. Reason: one command with one exit code is what hooks, agents and Arnaud can all run and read the same way, and changing lint rules late creates changes in every file.

---

## 6. Release and distribution

### 6.1 Google Play, for a new personal account

**Closed test before production.**

> "Developers with personal accounts created after November 13, 2023, must run a closed test for their app with a minimum of 12 testers who have been opted in continuously for at least 14 days." — https://support.google.com/googleplay/android-developer/answer/14151465?hl=en

> "At least 12 testers must be opted in to your closed test when you apply for production access, and they must have been opted in continuously for the preceding 14 days." — https://support.google.com/googleplay/android-developer/answer/14151465?hl=en

> "Internal testing: Before completing your app setup, you can quickly distribute builds to a small group of trusted testers." — https://support.google.com/googleplay/android-developer/answer/14151465?hl=en

After the 14 days comes a form with three parts ("About your closed test", "About your app/game", "About your production readiness"); "You must summarize your testing feedback when applying for production access."

**Account.**

> "There is a US$25 one-time registration fee." — https://support.google.com/googleplay/android-developer/answer/6112435?hl=en

> "Starting in early 2024, developers with new personal accounts will be required to verify that they have access to a real Android mobile device using the Play Console mobile app before they can make their app available on Google Play." — https://support.google.com/googleplay/android-developer/answer/14316361?hl=en

> "All developers must provide and verify a developer email address that will be shown on Google Play." — https://support.google.com/googleplay/android-developer/answer/10841920?hl=en

A personal account needs an "Official government identity document"; an organisation account also needs a D-U-N-S number (same page).

**Target API level.**

> "New apps and app updates must target Android 16 (API level 36) or higher to be submitted to Google Play; except for Wear OS, and Android Automotive OS apps" — https://support.google.com/googleplay/android-developer/answer/11926878?hl=en

In force since August 31, 2026. The Flutter default `targetSdk` is 36 (section 1.1). Targeting 36 has consequences for the screens, for example: "For apps targeting Android 16 (API level 36), R.attr#windowOptOutEdgeToEdgeEnforcement is deprecated and disabled, and your app can't opt-out of going edge-to-edge." (https://developer.android.com/about/versions/16/behavior-changes-16)

**Bundle, not APK, on Play.**

> "Important: From August 2021, new apps are required to publish with the Android App Bundle on Google Play." — https://developer.android.com/guide/app-bundle

`F build appbundle` writes `build/app/outputs/bundle/release/app.aab` (https://docs.flutter.dev/deployment/android).

**16 KB memory pages.**

> "all apps targeting Android 15 (API level 35) and higher must support 16 KB memory page sizes on 64-bit devices on Google Play." — https://developer.android.com/guide/practices/page-sizes

The check of that page (`zipalign -c -P 16 -v 4 <apk>`) on the debug APK of build B: `lib/arm64-v8a/libflutter.so (OK)` … `Verification successful`. It has to be run again when the recognition engine and the database add their native libraries.

**Data safety form and privacy policy.**

> "All developers that have an app published on Google Play must complete the Data safety form, including apps on closed, open, or production testing tracks." — https://support.google.com/googleplay/android-developer/answer/10787469?hl=en

> "Even developers with apps that do not collect any user data must complete this form and provide a link to their privacy policy." — https://support.google.com/googleplay/android-developer/answer/10787469?hl=en

> "On-device access/processing: User data accessed by your app that is only processed locally on the user’s device and not sent off device does not need to be disclosed." — https://support.google.com/googleplay/android-developer/answer/10787469?hl=en

> "You must link to a privacy policy on your store listing and within your app, even if your app doesn't access personal or sensitive user data or target children." — https://support.google.com/googleplay/android-developer/answer/9859455?hl=en

So a privacy policy at a public address and a link to it inside the application are part of the first version, even offline. The Google Drive backup, when it comes, sends data off the device and changes the answers of the form.

**Health policy.** A declaration is required from every application, whatever it does:

> "All developers that have an app published on Google Play must complete the Health apps declaration, including apps on closed testing, open testing, or production tracks." — https://support.google.com/googleplay/android-developer/answer/14738291?hl=en

> "Even developers with apps that do not offer any health features must complete this form and certify that no health features are offered through the app." — https://support.google.com/googleplay/android-developer/answer/14738291?hl=en

The categories of that form are "Health and fitness" (activity and fitness, nutrition, period tracking, sleep, stress), "Medical" (among them "Emergency and First Aid", "Medical Reference and Education") and "Medical Device Apps". None names an equipment checklist. If the application were declared under the health policy, this would apply:

> "Other health and medical apps must include a clear disclaimer in their app description indicating that the app is “not a medical device and does not diagnose, treat, cure, or prevent any medical condition.”" — https://support.google.com/googleplay/android-developer/answer/16679511?hl=en

Which answer fits this application is Arnaud's declaration to make; this research does not choose. No Play policy specific to safety checklists or diving was found (see "Not found").

### 6.2 Signing

> "Android uses two signing keys: upload and app signing." … "Developers upload an .aab or .apk file signed with an upload key to the Play Store." … "The end-users download the .apk file signed with an app signing key." — https://docs.flutter.dev/deployment/android

> "App signing key … Google uses this key to sign the final APKs delivered to users' devices. You can have Google generate this key, or you can provide your own. This key cannot be reset if you manage it yourself and lose it." — https://support.google.com/googleplay/android-developer/answer/9842756?hl=en

> "Upload key … If compromised or lost, Google can reset it for you." — https://support.google.com/googleplay/android-developer/answer/9842756?hl=en

The Flutter page gives the steps: `keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -storetype JKS -keysize 2048 -validity 10000 -alias upload`, a file `android/key.properties`, and a `signingConfigs` block in `android/app/build.gradle.kts`. "Keep the key.properties file private; don't check it into public source control." Both files go in `.gitignore`.

### 6.3 An APK on GitHub

> "if you're distributing your application by means other than the Play Store, an APK might be your only option." — https://docs.flutter.dev/deployment/android

`F build apk --split-per-abi` writes three APKs (armeabi-v7a, arm64-v8a, x86_64); without the flag, "a fat APK that contains your code compiled for all the target ABIs".

GitHub side:

> "Up to 1000 release assets may be associated with a single release. Each file included in a release must be under 2 GiB. There is no limit on the total size of a release, nor bandwidth usage." — https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases

A release is made on the web page ("At the top of the page, click Draft a new release" … "to include binary files such as compiled programs in your release, drag and drop or manually select files in the binaries box", https://docs.github.com/en/repositories/releasing-projects-on-github/managing-releases-in-a-repository) or with the Releases API. The `gh` tool is forbidden in this project (CLAUDE.md), so the upload is a manual step for Arnaud, or a `curl` call with a token he provides.

**The key decides whether the two channels are the same application.**

> "App upgrade: When the system is installing an update to an app, it compares the certificate(s) in the new version with those in the existing version. The system allows the update if the certificates match." — https://developer.android.com/studio/publish/app-signing

If Google generates the app signing key and the GitHub APK is signed with a key of ours, a diver cannot move from one channel to the other without uninstalling, and uninstalling deletes the local history (there is no backup in the first version). Google documents two ways to keep one signature:

> "If you distribute through other app stores and want to use the same signing key everywhere, you have two options:" … "Let Google generate your app signing key, then download a signed, universal APK from Play Console or the Play Developer API to distribute elsewhere." … "Generate the app signing key you want to use for all app stores and transfer a copy of it to Google when you configure Play App Signing." — https://support.google.com/googleplay/android-developer/answer/9842756?hl=en

> "A signed, universal APK is a single, installable APK that is signed with the same app signing key used by Play App Signing for your app. You can distribute this APK on other app stores and distribution channels such as websites so that wherever you distribute your app, it’s signed with the same key." — https://support.google.com/googleplay/android-developer/answer/9006925?hl=en

> "Important: If you want to use the same signing key across multiple stores, make sure to provide your own signing key when you configure Play App Signing, instead of having Google generate one for you." — https://developer.android.com/studio/publish/app-signing

With the first way the key stays with Google and every GitHub release depends on Play Console. With the second there is no dependency on Play, and the key is ours to keep safe.

**Developer verification** concerns APKs installed outside Play:

> "Android requires all apps to be registered by verified developers for users to install them on certified Android devices." — https://developer.android.com/developer-verification/guides

> "If you distribute your app through other stores, or if users sideload your app directly, these new verification requirements won't apply to your app yet." … "we still recommend that you plan to complete your verification before the global rollout begins in 2027." — https://developer.android.com/developer-verification/guides/faq

> "developers with a Play Console account can use it as the single place to manage all their verification requirements, including for their apps distributed outside of Play." — https://developer.android.com/developer-verification/guides/faq

> "If you use Play App Signing, we have the necessary information to securely identify your ownership. Your eligible apps will be part of the automatic registration process." — https://developer.android.com/developer-verification/guides/faq

### Recommendation 6

Publish on Play as an app bundle with Play App Signing and an upload key kept out of the repository; start the internal track as soon as a build exists and the closed test (12 testers, 14 days) as early as possible, because it is the longest fixed delay of the release; prepare the privacy policy, the Data safety form and the Health apps declaration with Arnaud; publish on GitHub the signed, universal APK downloaded from Play Console, so both channels carry the same signature. Reason: these are the requirements quoted above for a new personal account; one signature lets a diver change channel without losing the history; and it needs no second key to protect. If independence from Play matters more ("Distribution should not be a blocker", REQUIREMENTS.md), the second way of 6.3 replaces the last point; the choice has to be made before the first upload, and it is Arnaud's.

---

## 7. Several agents developing in parallel

### 7.1 What Claude Code offers (documentation of 2026-12-02)

> "Claude Code has five ways to work on several tasks at once: [subagents](https://code.claude.com/docs/en/sub-agents.md), [agent view](https://code.claude.com/docs/en/agent-view.md), [agent teams](https://code.claude.com/docs/en/agent-teams.md), [dynamic workflows](https://code.claude.com/docs/en/workflows.md), and [projects](https://code.claude.com/docs/en/claude-projects.md)." — https://code.claude.com/docs/en/agents.md

> "**Do the tasks touch the same files?** Isolate the work with [worktrees](https://code.claude.com/docs/en/worktrees.md). Subagents and sessions you run yourself can each use a separate worktree. Agent teams don't isolate teammates in worktrees" — https://code.claude.com/docs/en/agents.md

> "Agent teams are experimental and disabled by default." — https://code.claude.com/docs/en/agent-teams.md

> "A dynamic workflow is a JavaScript script that orchestrates many [subagents](https://code.claude.com/docs/en/sub-agents.md) at once." — https://code.claude.com/docs/en/workflows.md

The project already runs workflows (`tools/workflows/*.js`, HANDOFF.md, "Methods used so far").

### 7.2 Sub-agent definitions (`.claude/agents/*.md`)

> "Subagent files use YAML frontmatter for configuration, followed by the system prompt in Markdown" — https://code.claude.com/docs/en/sub-agents.md

> "Only `name` and `description` are required." — https://code.claude.com/docs/en/sub-agents.md

Fields that matter here (same page, "Frontmatter reference"): `tools` and `disallowedTools`, `model`, `permissionMode`, `maxTurns`, `skills` ("The full skill content is injected"), `hooks`, `isolation` ("Set to `worktree` to run the subagent in a temporary [git worktree]"), `background`.

What a sub-agent knows when it starts:

> "Each subagent starts with a fresh, isolated context window. It doesn't see your conversation history, the skills you've already invoked, or the files Claude has already read." — https://code.claude.com/docs/en/sub-agents.md

> "**CLAUDE.md files**: every level of the [CLAUDE.md hierarchy](https://code.claude.com/docs/en/memory.md#how-claude-md-files-load) the main conversation loads" … "The built-in Explore, Plan, and [`web-fetch`](https://code.claude.com/docs/en/tools-reference#web-fetch-subagent) agents skip this." — https://code.claude.com/docs/en/sub-agents.md

So a custom agent receives the project CLAUDE.md (the safety rule included), and the built-in Explore and Plan agents do not, as CLAUDE.md already says. Writing the safety rule in the body of each agent definition makes it independent of that.

Limits: "By default, at least 20 subagents can run at once in a session." and "By default, a subagent can spawn subagents of its own, up to three layers below the main conversation." (same page). A read-only agent is made with `tools: Read, Glob, Grep` — but "The subagent can still change files through Bash" when Bash is listed.

### 7.3 Worktrees: how agents write at the same time without colliding

> "Subagents can run in their own worktrees so parallel edits don't conflict. Ask Claude to "use worktrees for your agents", or add `isolation: worktree` to the frontmatter of a [custom subagent](https://code.claude.com/docs/en/sub-agents.md#supported-frontmatter-fields)." — https://code.claude.com/docs/en/worktrees.md

The isolation is enforced by the tool, not by the agent's good will:

> "**File edits**: Claude Code blocks an `Edit`, `Write`, or `NotebookEdit` that targets a path in the main checkout." — https://code.claude.com/docs/en/worktrees.md

> "**Git redirects**: Claude Code blocks a Bash or Monitor command that redirects git into the main checkout." — https://code.claude.com/docs/en/worktrees.md

with one stated gap: "None of them tracks which files a shell command writes, so a command that writes into the main checkout without running git there, such as `cp` or a shell redirect, isn't refused by them."

**Where a worktree starts from — a trap for this repository.**

> "Subagent worktrees use the same [base branch](#choose-the-base-branch) as `--worktree`, so they branch from your repository's default branch unless `worktree.baseRef` is set to `"head"`." — https://code.claude.com/docs/en/worktrees.md

> "`"fresh"` (default): branch from the repository's default branch on the remote, usually `main`, so the worktree starts from a clean tree matching the remote." — https://code.claude.com/docs/en/worktrees.md

> "`"head"`: branch from your current local `HEAD`, so the worktree carries your unpushed commits and feature-branch state. Use this when isolating subagents that need to operate on in-progress work." — https://code.claude.com/docs/en/worktrees.md

Local `main` is 27 commits ahead of `origin/main` (0.2) and the project does not push unless Arnaud asks. With the default, every agent would work on the state of the remote, without the last 27 commits. The setting is `{"worktree": {"baseRef": "head"}}`.

**What a new worktree lacks.** "A worktree is a fresh checkout, so untracked files like `.env` or `.env.local` from your main repository are not present." For Flutter that is `.dart_tool/`, `build/` and `android/local.properties` (all in the template's `.gitignore`): each worktree runs `F pub get` first. A `.worktreeinclude` file can copy ignored files, but the signing files must never be copied to agents.

**What happens to the work.** "**Changed files, untracked files, or new commits**: the worktree stays until it qualifies for the [periodic sweep](#clean-up-subagent-and-background-session-worktrees)." and "**A clean `git status` and no new commits**: Claude Code can remove the worktree right away." (same page). The sweep "leaves a worktree in place" when "The worktree still holds work: changed or untracked files, or unpushed commits."

**The rule "only the main session commits".** CLAUDE.md gives its reason: "parallel commits in one working tree collide". A worktree is "a separate working directory with its own files and branch, sharing the same repository history and remote as your main checkout" (worktrees page), so a commit made by an agent inside its worktree goes to that branch and does not change `main` or the files of the other agents; the documentation treats "new commits" in a sub-agent worktree as a normal outcome. The rule can therefore become: an agent may commit only on the branch of its own worktree; only the main session changes `main`, by merging one branch at a time. This changes a rule of CLAUDE.md, so it needs Arnaud's agreement.

Two more facts for the design: the `.git` directory is shared ("git commands in a worktree write to the main repository's shared `.git` directory"), and a sub-agent in a worktree "takes the instruction files it starts with from your main conversation, not from its worktree".

### 7.4 Permissions: so background agents do not wait for a prompt

> "**Background subagents** run concurrently while you continue working. When a background subagent reaches a tool call that needs permission, Claude Code surfaces the prompt in your main session and names the subagent that is asking." — https://code.claude.com/docs/en/sub-agents.md

> "With nothing configured, a subagent other than [`web-fetch`](https://code.claude.com/docs/en/tools-reference#web-fetch-subagent) that Claude spawns from your main conversation starts in the background." — https://code.claude.com/docs/en/sub-agents.md

So every command that is not allowed in advance stops an agent until someone answers. The allow list:

> "Shared project | `.claude/settings.json` | Everyone working in the folder that contains it. In a git repository, commit it so teammates get it" — https://code.claude.com/docs/en/settings.md

> "Rules are evaluated in order: deny, then ask, then allow. The first match in that order determines the outcome, and rule specificity doesn't change the order." — https://code.claude.com/docs/en/permissions.md

> "A `*` in a Bash rule matches any text, including spaces, so one rule covers a family of commands. A rule with no `*` matches one exact command." — https://code.claude.com/docs/en/permissions.md

> "Every subcommand must be allowed for a compound command to run without a prompt" — https://code.claude.com/docs/en/permissions.md

> "`permissions.allow` rules and `permissions.additionalDirectories` entries in a project's `.claude/settings.json` grant capability, so Claude Code applies them only after you accept the [workspace trust dialog](https://code.claude.com/docs/en/security.md#additional-safeguards) for that folder." — https://code.claude.com/docs/en/permissions.md

Approvals given during a session are shared with the worktrees: "The rule applies in the main checkout and in every other worktree of the repository" (worktrees page).

Limits of the rules, which matter for the three hard rules of this project (no `gh`, no push, no change under `input_data/`):

> "Permission rules are enforced by Claude Code, not by the model. Instructions in your prompt or `CLAUDE.md` shape what Claude tries to do, but they don't change these rules." — https://code.claude.com/docs/en/permissions.md

> "It doesn't match the same program invoked in a different form, so a deny or ask rule covers the invocation Claude usually produces and isn't a security boundary around the program." — https://code.claude.com/docs/en/permissions.md

(the page's own example: `Bash(git push *)` does not stop `git -C . push origin main`). For files: "`Edit` rules apply to all built-in tools that edit files", with paths in gitignore syntax where "`/path`" is "Path relative to the settings source", and "use `Edit(docs/**)` in place of `Write(docs/**)`". One more limit, for agents in worktrees: a rule that starts with `/` is anchored ("Project settings at `.claude/settings.json` | `<primary working directory>/path`", and "in a [worktree](https://code.claude.com/docs/en/worktrees.md) session, a shared rule such as `Edit(/src/**)` matches that worktree's own `src/` directory", same page). A sub-agent's worktree is a folder inside the main session's directory (`.claude/worktrees/…`), and the page does not say whether `Edit(/input_data/**)` also covers the copy of `input_data/` inside it. Not tested.

Deny rules are therefore a first barrier. The second is a `PreToolUse` hook that reads the whole command (7.5). The third costs nothing: before merging a branch, `git diff --name-only main...<branch>` must list no path under `input_data/`.

Because a rule matches the text of the command, the long Flutter path has to be typed the same way every time. Short wrapper scripts in the repository (`tools/check.sh`, and one for the device run) give stable names to allow.

Sketch of `.claude/settings.json` (to be adjusted and tested in step 7; not created):

```json
{
  "worktree": { "baseRef": "head" },
  "permissions": {
    "allow": [
      "Bash(tools/check.sh)",
      "Bash(tools/check.sh *)",
      "Bash(/home/arnaud/Local_Installs/flutter/bin/flutter pub get)",
      "Bash(/home/arnaud/Local_Installs/flutter/bin/flutter gen-l10n)",
      "Bash(/home/arnaud/Local_Installs/flutter/bin/flutter analyze *)",
      "Bash(/home/arnaud/Local_Installs/flutter/bin/flutter test *)",
      "Bash(/home/arnaud/Local_Installs/flutter/bin/dart format *)",
      "Bash(git status *)", "Bash(git diff *)", "Bash(git log *)"
    ],
    "deny": [
      "Bash(gh *)",
      "Bash(git push *)",
      "Edit(/input_data/**)",
      "Edit(/.claude/worktrees/*/input_data/**)"
    ]
  }
}
```

### 7.5 Hooks: pass or fail decided by a command

> "Exit with code 2 to block the action. On [events that can block](#exit-code-2-behavior-per-event), Claude Code stops the action: a `PreToolUse` hook blocks the tool call" — https://code.claude.com/docs/en/hooks.md

From the table "Exit code 2 behavior per event" of that page: `PreToolUse` — "Blocks the tool call"; `Stop` — "Prevents Claude from stopping, continues the conversation"; `SubagentStop` — "Prevents the subagent from stopping".

> "A hook that blocks by exiting 2 routes the same way as `reason`: Claude receives the stderr message as the explanation for why it should continue." — https://code.claude.com/docs/en/hooks.md

> "Claude Code applies an 8-consecutive-continuation cap: after stop hooks have continued the turn eight times in a row, Claude Code overrides the next block and ends the turn." — https://code.claude.com/docs/en/hooks.md

Hooks see which agent they run in (`agent_id`, `agent_type`) and where (`cwd`), and can be set for one agent in its definition:

> "**In the subagent's frontmatter**: define hooks that run only while that subagent is active" — https://code.claude.com/docs/en/sub-agents.md

> "`Stop` | (none) | When the subagent finishes (converted to `SubagentStop` at runtime)" — https://code.claude.com/docs/en/sub-agents.md

> "Hooks on tool events from [settings files, managed policy settings, and plugins](https://code.claude.com/docs/en/hooks.md#hook-locations) all apply inside subagents." — https://code.claude.com/docs/en/sub-agents.md

Two details for a hook that runs the check in an agent's worktree. The script is found from the main checkout and the worktree comes in the input: "`${CLAUDE_PROJECT_DIR}` stays put: it still points at the project root where the session started" and "`cwd` follows Claude: the `cwd` field in the hook's [input JSON](#common-input-fields) is the worktree root after Claude enters a worktree" (hooks page; written for a session that enters a worktree — that a sub-agent's `SubagentStop` input carries its worktree in `cwd` is expected but was not run). And the time allowed: `timeout` is "Seconds before canceling", with "Defaults: 600 for `command`, `http`, and `mcp_tool`", which is enough for the host tests but must be watched as the suite grows.

So a development agent can be made unable to finish while `tools/check.sh` fails in its worktree: the hook runs the script in `cwd`, and on failure exits 2 with the end of the output on stderr. After eight refusals in a row the agent stops anyway, so the hook is a help and not the judge: the main session runs the script again on the merged result.

The general advice of the documentation is the same as the project's wish:

> "Give Claude something it can run that comes back pass or fail. Once it has that, it can keep going on its own and you don't have to watch." — https://code.claude.com/docs/en/best-practices.md

> "Whichever option you use, ask Claude for *evidence*: the command it ran and its output, or the screenshot. "All tests pass" on its own tells you very little" — https://code.claude.com/docs/en/best-practices.md

### 7.6 Proposed way of working

1. **One task, one agent, one worktree, one set of files.** The plan cuts the work into tasks that own separate folders. Files that every feature touches (`pubspec.yaml`, the ARB files, the database schema, the navigation) are changed by the main session, or by one task at a time; they are where merges would collide.
2. **Agent definitions in `.claude/agents/`**, for example: a developer agent (`isolation: worktree`, a `Stop` hook that runs `tools/check.sh`, the safety rule and the "Questions for Arnaud" rule in its body); a reviewer agent without `Edit` and `Write`, which reads a diff against the plan and REQUIREMENTS.md; a device agent that preloads the Genymotion skill and is the only one allowed to start devices.
3. **`.claude/settings.json` committed**, with `worktree.baseRef: "head"`, the allow list of 7.4, the deny rules, and a `PreToolUse` hook on Bash that refuses `gh`, any `git push`, and any write under `input_data/`, whatever the form of the command.
4. **An agent finishes with evidence**: the last lines of `tools/check.sh` and the name of its branch. Its opinion is not a result.
5. **The main session integrates**: it merges one branch into `main`, runs `tools/check.sh` on the result, and keeps the merge only when the script exits 0. A branch that fails goes back to its agent (`SendMessage` resumes it with its context) or is dropped.
6. **Device tests run after integration**, from the main checkout, by the device agent: `fanout.sh start`, one test process per serial, `fanout.sh stop --run <run_id>` in every case. Their result file (`--file-reporter json:…`) is the proof.
7. **Number of agents**: under ten per workflow, as HANDOFF.md says; the tool allows 20 at once by default.

### Recommendation 7

Use custom sub-agents with `isolation: worktree`, a committed `.claude/settings.json` (base ref `head`, allow list, deny rules, hooks), and one script, `tools/check.sh`, as the only judge, run by a stop hook in each agent and again by the main session after each merge; let agents commit on their own worktree branch and keep `main` for the main session. Reason: worktrees are the mechanism the documentation gives for parallel edits and Claude Code enforces them; prompts are the documented reason background agents stall; and an exit code is the same for an agent, a hook and Arnaud. Agent teams are left out because they are experimental and do not isolate files.

---

## 8. iOS later: what to avoid now

**Check the platform list of every plugin before adding it.** The pub.dev API gives it (`flutter.plugin.platforms` of the latest version), read today:

| Package | Version | Platforms |
|---|---|---|
| flutter_local_notifications | 23.0.4 | android, ios, linux, macos, web, windows |
| wakelock_plus | 1.8.2 | android, ios, linux, macos, tvos, web, windows |
| image_picker | 1.2.4 | android, ios, linux, macos, web, windows |
| camera | 0.12.2 | android, ios, web |
| file_picker | 13.4.1 | android, ios, linux, macos, web, windows |
| permission_handler | 13.0.2 | android, ios, web, windows |
| flutter_timezone | 5.1.1 | android, ios, linux, macos, web, windows |
| google_mlkit_text_recognition | 1.0.3 | android, ios |
| workmanager | 0.10.10 | android, ios, macos, web |
| patrol (tests) | 4.12.0 | android, ios, macos, web |
| **android_alarm_manager_plus** | 5.1.2 | **android only** |

> "You can also browse the packages on pub.dev by filtering on Android, iOS, web, Linux, Windows, macOS, or any combination thereof." — https://docs.flutter.dev/packages-and-plugins/using-packages

**Avoid platform channels of our own; if one is needed, generate it.**

> "While Pigeon, FFIgen, and JNIgen are recommended for new projects, platform channels remain available for low-level message passing and maintaining existing codebases." — https://docs.flutter.dev/platform-integration/platform-channels

Every channel written for Android has to be written again in Swift for iOS. The only native need seen in this research, the screen flag, is covered by a plugin (3.6).

**Keep plugins behind interfaces of our own** (quote in 4.1): the iOS port then changes one implementation, not the screens.

**Differences already visible in the documentation of the plugins:**

- Notifications: "There is a limit imposed by iOS where it will only keep the 64 notifications that were last set on any iOS versions newer than 9." (https://pub.dev/packages/flutter_local_notifications). The number of pending reminders has to stay small, which the design of Recommendation 3 does (a few per cell).
- Background work: on iOS the system chooses the moment (quote in 3.5). A design that needs code to run in the background on a schedule would not port; scheduling dated notifications does.
- The exact-alarm permissions and the boot receiver of section 3 are Android concepts; they stay inside the Android implementation of the notification interface.

**What the port itself needs, outside the code:**

> "Xcode is required to build and release your app. You must use a device running macOS to follow this guide." — https://docs.flutter.dev/deployment/ios

> "To publish your app to the App Store, you must first enroll in the Apple Developer Program." — https://docs.flutter.dev/deployment/ios

This machine runs Linux (`F doctor`: "Fedora Linux 43"), so nothing iOS can be built or tested here, and Genymotion provides Android devices only. The `ios/` folder can be generated later with `F create --platforms ios .` (section 1.3 shows the command adding a platform to an existing project); the `--org` chosen now becomes the prefix of the iOS bundle identifier (1.4).

### Recommendation 8

Write no platform-specific code in the first version: only plugins whose platform list on pub.dev includes iOS, each behind an interface of our own, no `MethodChannel` of ours, no feature that depends on code running in the background. Generate the `ios/` folder only when the port starts. Reason: it costs nothing now, the table shows that every plugin considered here except `android_alarm_manager_plus` supports iOS, and an `ios/` folder that nobody can build on this machine would only go stale.

---

## Not found

- **A command-line or API way to choose the injected media** on Genymotion Cloud or Desktop. Searched: the skill (all files), https://docs.genymotion.com/features/media_injection/, https://docs.genymotion.com/features/camera/, the Genymotion Shell page, the Desktop and SaaS changelogs, the web player README, and GitHub discussion 66 of the Genymobile organisation. Only the widget is documented.
- **The camera resolution of Genymotion Cloud devices.** Only the Desktop changelog gives a number (720p).
- **A Google Play policy about dive, safety-equipment or checklist applications.** Searched the Health Content and Services policy page and the Health apps declaration page; neither names this kind of application.
- **Whether `flutter test integration_test --coverage` writes coverage when the target is an Android device.** The source accepts the flag and the Linux target works; no Android device was started.
- **The exact device id that `flutter devices` shows for a Genymotion Cloud instance** (expected: its ADB serial). No device was started.
- **Whether two `flutter test integration_test -d <serial>` processes can run at the same time from one checkout.** Not in the documentation read; not tested.
- **Whether `adb` 30.0.0 and 37.0.1 disturb each other** on this machine. Only the skill's general statement was found.
- **The `lcov` manual** (for a built-in "fail under" option): the two addresses tried on raw.githubusercontent.com returned 404, and `lcov` is not installed. The `awk` script replaces it.
- **The documentation of `alchemist`, `very_good_analysis` and Patrol's native set-up** was not read beyond their pub.dev page; only versions and dates are reported.
- **An official Flutter page on translating data** (as opposed to interface strings). The internationalisation page covers interface strings only.
- **Hooks, the settings file and the agent definitions of section 7 were not run.** They are sketches built from the documentation quoted there. In particular: the `cwd` a `SubagentStop` hook receives for an agent in a worktree, and whether an anchored `Edit(/input_data/**)` rule covers the worktree copies.
- **How the plugins of section 3 behave on the Linux target.** The Linux build with them passes; no test called them there.

## Questions for Arnaud

1. Application ID (permanent after the first Play upload, also names the iOS app): which reverse domain, which name, and which name under the icon?
2. Apache licence: who is the copyright owner in the notices, and do you want the header in every source file?
3. Play account: do you have one? Personal, created after 2023-11-13 (then 12 testers for 14 days), or organisation? Can you find 12 testers?
4. GitHub APK: same signature as Play, so divers can switch without losing history? Through Play's generated APK (simple), or our own key given to Play (independent)?
5. Play requires a Health apps declaration and a privacy policy link. What do you declare, and where is the policy hosted?
6. Coverage 85%: unit and widget tests alone, or merged with device tests? May generated code be excluded?
7. Numbers: outside English, show 0,90 or always 0.90? When typing, accept both "." and "," as the decimal separator?
8. Who checks the Spanish, German and Polish text of the checklists before release?
9. Cell "nearing end of life" notification: how long before the limit does it start, and does it repeat?
10. Media injection is only documented as a widget. Do you know a scripted way? If not, is a manual step acceptable? Is 720p enough for a full sheet, or should import also accept gallery pictures?
11. `gmsaas` uses another SDK (adb 30.0.0) than Flutter (adb 37.0.1). Will you run `gmsaas config set android-sdk-path /home/arnaud/Android/Sdk`?
12. `gmtool license info` says the Desktop licence expires on 2026-12-04. Will it be renewed?
13. May an agent commit on its own worktree branch, while only the main session merges into `main`? And start agents from local `main` (27 commits ahead), or push first?
14. May we commit a `.genymotion.json` (cloud platform, the Android 16 recipe, `maxInstances` 10)? The skill stops at 5 by default.
