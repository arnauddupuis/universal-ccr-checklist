// Copyright 2026 Arnaud Dupuis
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

export const meta = {
  name: 'trip-device-tests',
  description: 'The trip build on an Android 16 Genymotion Cloud device: the integration tests of the gates (save and kill, the timer in the background, the outcomes, the cell reminder, durable saving, the disclaimer), then the release-mode package: built in the checked checkout, its merged manifest read, installed and started on a device. Two device-testers one after the other, on Opus 5.5; each stops the instance it started.',
  phases: [
    { title: 'Integration tests', detail: 'the integration tests on a cloud device, phase by phase' },
    { title: 'Release package', detail: 'the release-mode package: built, its permissions read, installed and started on a cloud device' },
  ],
}

// args: { checkout, commit }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const M5 = 'docs/step-7/reviews/m5/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const COMMON = (scratch, instance) => `THE SITUATION. Arnaud, the domain expert and the only user so far, leaves on a dive trip on Sunday 2026-12-13 and will run the Sidewinder checklist in this application on his own phone, a Pixel 8a on Android 16 (decision D60 of docs/step-7/decisions.md). Milestones M5, M6 and M7 were built in four waves and are on main; tools/check.sh passes (5390 tests, the integration tests on the Linux target included); an audit found nothing to correct in the code (decision D70). NOTHING OF THE TRIP BUILD HAS RUN ON A DEVICE YET: you are the first. The plan of the device tests is ${M5}trip-build-plan.md, section 7; decisions D62 (f), D69 (c) and D70 (a), (c) correct it.

THE CHECKOUT TO TEST, AS IT IS: ${args.checkout} (a detached checkout at ${args.commit}; tools/check.sh has run in it on this very tree: its packages and its generated files are there and are the right ones). Start every Bash call with "cd ${args.checkout} &&"; check first "git rev-parse --short HEAD" (${args.commit}) and "git status --short" (empty). You change NO file of the checkout (what a build writes under build/, .dart_tool/ and android/ local files is not a change of the code; "git status --short" must be empty at the end too: say if it is not). You fix nothing: a test that fails is reported with its output. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH); the Android SDK is /home/arnaud/Android/Sdk (adb in platform-tools, aapt2 in build-tools/<version>/).

${NO_ADVISOR}

THE DEVICE. Genymotion Cloud through the genymotion skill (gmsaas is on PATH): Android 16, the recipe of REQUIREMENTS.md, "Tooling": "gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb ${instance}", then "gmsaas instances adbconnect <uuid>". ONE instance, named ${instance}. An instance named "demo-android-16" may be listed on the account: IT IS NOT OURS: never start, stop, connect to or change it. Before any test on the device: "adb -s <serial> shell wm dismiss-keyguard" and "adb -s <serial> shell svc power stayon true". ALWAYS STOP THE INSTANCE YOU STARTED, also when a test fails or you give up ("gmsaas instances stop <uuid>"), then "gmsaas instances list" and quote it in your report: only instances that are not ours may be left. If you are about to run out of time or of anything, stop the instance FIRST and report what was done.

YOUR SCRATCH FOLDER, yours alone: ${scratch} (create it). Every log goes there (one file per command, named by the test and its phase), and a file progress.md that you update after EACH test with its command, its exit code and its verdict: if you are cut, that file is what is left. Never write or delete anything else under /tmp, and nothing in ${ROOT} outside the checkout's own build folders.

NOTHING FROM MEMORY about rebreathers, cells or limits: you judge no diving content; you report what the tests print. A point you cannot settle is said as such, never guessed. Arnaud is travelling: nothing is asked of him; "Questions for Arnaud" is "none" unless a diving question that no file answers comes up.`

const TESTS = `You are called as the device-tester of this project.

${COMMON(SP + 'dt-trip-tests', 'trip-dt-tests')}

WHAT TO RUN, in this order, each as the HEADER COMMENT of its file says (read each header whole before you run the file: the headers were rewritten in waves 3 and 4 and win over the plan and over older reports; where a header and this brief differ, follow the header and say so). For each test and each phase: the exact command, its exit code, the lines it prints for a device tester (quoted), and one word: pass, fail, or not run (why).
1. integration_test/disclaimer_test.dart (the gate of M0: a regression).
2. integration_test/durable_saving_test.dart (decision D34: one durable transaction per change of a field; it prints a line "durable saving: ..." with the median time of a save: quote it; D34 looks at the choice again only above 50 ms at the median).
3. integration_test/save_and_kill_test.dart (the gate of M5: what a diver typed survives a kill): its phases "write", then "adb shell am force-stop io.github.arnauddupuis.universalccrchecklist", then "read", with --no-uninstall as its header says; it prints lines that start with "SAVE AND KILL:".
4. integration_test/outcomes_test.dart (the gate of M7 on the application as it starts: one checklist completed, one aborted, one cancelled): FIRST with no phase (temporary folders; it prints four lines that start with "OUTCOMES:"); THEN its installed phase ("--dart-define=OUTCOMES_PHASE=installed --no-uninstall": allowed here because this is a Genymotion device with no run in progress: decision D69 (c)); after the installed phase, look at the application on the device if you can (a screenshot of the screen of "Outcomes fixture unit" and of its past checklists, saved in your scratch folder).
5. THE SAME outcomes test with no phase AT THE LARGEST TEXT: "adb shell settings put system font_scale 2.0", run it, then put the scale back to 1.0 ("the drags that reveal rows of the lists on a small screen" are what only a device shows: ${M5}wave-4-review-x.md, "FOR THE DEVICE TESTER"). A failure here is reported with the row it could not reach; it does not stop the rest.
6. integration_test/timer_background_test.dart (the gate of M6: the phone alerts at the end of a timer when the application is in the background or the phone is locked): every device phase of its header ("background", "schedule" then "observe", and the phase of the refused case), built and started as the header says (NOT with "flutter test" where the header says so: its force-stop removes the alarms), with the permissions granted or refused through adb as the header says; it prints lines that start with "TIMER ALERT GATE:". Since wave 4 the phases "background" and "schedule" FAIL unless notifications and exact alarms are granted: a red there with the grants missing is the test working; say which it was. Cross-check one posted alert with "adb shell dumpsys notification --noredact".
7. integration_test/cell_notification_test.dart (the gate of M4: a regression of the cell reminders now that the timer alerts share the notifications): its phases as its header says; the proof that the alarm survives a restart is the reading of "adb shell dumpsys alarm" after the reboot and BEFORE the next flutter test (decision D62 (f)); --no-uninstall on every phase but the last.
8. ONE look that no test gives: with a run in progress left by a phase above, or started by you through the application if that is simple, "adb shell dumpsys window | grep -i KEEP_SCREEN_ON" while the run screen is in front, and again on the home screen: the flag only on the run screen (PLAT-10). If it is not simple, say "not run".
If the time is short, the order above is the order of importance but for 6, which comes right after 4.

YOUR REPORT (it is saved as a document of the project): the device (the recipe, the Android version that "adb shell getprop ro.build.version.release" prints, the screen size); a table: test, phase, command, exit code, verdict; under it, for each, the lines printed; what failed, with the last 40 lines of its log and what you think it shows (a defect of the application, of the test, or of the device), without correcting anything; what only a device showed; what you did not run and why; the instance stopped, with the output of "gmsaas instances list"; "git status --short" of the checkout at the end; "Questions for Arnaud" (or "none").`

const PACKAGE = (tests) => `You are called as the device-tester of this project.

${COMMON(SP + 'dt-trip-package', 'trip-dt-package')}

YOUR TASK: THE RELEASE-MODE PACKAGE THAT GOES ON ARNAUD'S PHONE (decision D61 (m): a release-mode package signed on this machine, installed by hand; android/app/build.gradle.kts signs a release build with the debug key of this machine: say which key signed it, as "apksigner verify --print-certs" or "keytool -printcert -jarfile" prints it; a later build signed with the release key will not update it). You build it, read it, install it on a cloud device and see that it starts. You run NO test on it and NEVER connect to a phone.
1. BEFORE THE BUILD (decision D70 (a): the generated checklist files are not committed, and a stale one would ship an old checklist): generate the checklist files again into your scratch folder ("python3 -I -B tools/content/generate.py" as tools/check.sh calls it: read the script for the exact arguments, with your scratch folder as the output) and compare each with the file of the same name in assets/checklists/ ("cmp": byte for byte). If one differs, STOP: no build; report the difference.
2. THE BUILD: "flutter build apk --release" in the checkout. Report: the exit code, the last lines, the path, the size and the sha256 of the package; the version name and code, the application identifier, minSdk and targetSdk as "aapt2 dump badging" prints them (REQUIREMENTS.md and docs/HANDOFF.md, "Milestone M0": io.github.arnauddupuis.universalccrchecklist, label "CCR Checklist", minSdk 34, targetSdk 36).
3. THE MERGED MANIFEST: "aapt2 dump permissions <apk>": EVERY permission, quoted. Expected, from the plan (section 7, point 5) and the reports: NO android.permission.INTERNET (the application is offline: REQUIREMENTS.md, "Offline first"; PLAT-07); RECEIVE_BOOT_COMPLETED and SCHEDULE_EXACT_ALARM (declared by the application), POST_NOTIFICATIONS and VIBRATE (from the notification plugin). Any other permission is listed with where it comes from if you can find it (the merged manifest under build/app/intermediates/merged_manifests or the manifest-merger report). Compare with docs/step-7/m2-release-package.txt (the package of milestone M2) and say what changed. Also: the receivers and services declared, and that the package holds assets/checklists/sidewinder.json, cell-types.json and app-texts.json ("unzip -l <apk> | grep checklists") and the three libsqlite3.so.
4. ON THE DEVICE: "adb install" the release package; start it ("adb shell am start -n io.github.arnauddupuis.universalccrchecklist/.MainActivity"); after 15 seconds: the process is alive ("adb shell pidof ..."), and "adb logcat -d" holds no FATAL EXCEPTION and no "E/flutter" of ours (quote what it holds). A screenshot ("adb exec-out screencap -p") of what is shown, saved in your scratch folder: it should be the disclaimer. Then, with "adb shell uiautomator dump" to find the bounds of "Accept" and "adb shell input tap", accept the disclaimer and dump the screen again: report the texts that the home screen shows (they are what a diver reads on a new installation: quote them all; the Sidewinder should be listed with the notice that it is a draft). If you can, go one step further the same way: the settings or the creation of a unit, only as far as it is simple: this is a smoke test, not a test of the application. Then "adb shell settings put system font_scale 2.0", start the application again, a screenshot, and back to 1.0. Then: "adb shell am force-stop", start again: it starts (the database of the first start is opened again).
5. KEEP THE PACKAGE: copy it to ${SP}dt-trip-package/universal-ccr-checklist-trip-${args.commit}.apk and say its sha256 again. Do not delete build/app/outputs.

YOUR REPORT (it is saved as a document of the project): each numbered point with its commands, exit codes and quoted output; the package (path of the copy, size, sha256, who signed it); the permissions; what the device showed, with the paths of the screenshots; what failed or looked wrong, without correcting anything; what you did not do and why; the instance stopped, with the output of "gmsaas instances list"; "git status --short" of the checkout at the end; "TO TELL ARNAUD WHEN HE INSTALLS IT" (facts from what you saw and from the files only: how the package is installed, what the first screens ask); "Questions for Arnaud" (or "none").

WHAT THE DEVICE TESTER BEFORE YOU REPORTED ON THE INTEGRATION TESTS (for your information; it used another instance, which it stopped; if it says an instance may still run, do not touch it: say so):
${tests || '(it returned no report: it may have been cut by a usage limit)'}`

phase('Integration tests')
const tests = await agent(TESTS, { label: 'device-tester: the integration tests of the trip build on an Android 16 cloud device', phase: 'Integration tests', agentType: 'device-tester' })
phase('Release package')
const pkg = await agent(PACKAGE(tests), { label: 'device-tester: the release-mode package, built, read, installed and started', phase: 'Release package', agentType: 'device-tester' })
return { tests, pkg }
