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
  name: 'trip-k19-device-run',
  description: 'One short device run of the package built from main after K19 (decision D119 (g)): the package, the three notification channels on a fresh install and over e231f67, the refusal to delete a cell in view, the new lines of the settings screen, one end of a timer on each choice. One device-tester.',
  phases: [ { title: 'Device', detail: 'build, install, channels, pictures, three ends of a timer' } ],
}

// args: { checkout, commit, has, has_sha }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/home/arnaud/.claude/jobs/1e84495a/tmp/'
const PKG = 'io.github.arnauddupuis.universalccrchecklist'

const A = `You are called as the device-tester of this project.

THE SITUATION. Arnaud, the domain expert and the only user so far, has the package e231f67 (versionCode 1041) on his phone (a Pixel 8a, Android 16). On 2026-12-23 a package built from main (4ee1902) was run on cloud devices: ${ROOT}/docs/step-7/trip-release-package-17.md (every changed screen photographed) and ${ROOT}/docs/step-7/trip-release-package-18.md (the alerts timed): READ BOTH, they are your method (how a channel is read from "dumpsys notification", how an end of a timer is timed against its moment from "dumpsys alarm" and the posted record, how the pictures are indexed) and your reference for what was right. That package was NOT given to him: the round K19 (decision D119 of ${ROOT}/docs/step-7/decisions.md: READ THE ROW WHOLE; its reviews ${ROOT}/docs/step-7/reviews/m5/round-k19-review.md and round-k19b-review.md, each with a part "FOR THE DEVICE TESTER": READ THEM) corrected three points: the outcome of a write on the screens of a cell is brought into view; the settings screen says each state in which Android changed the channel of the chosen alert; a failed read of the kept choice no longer moves an adopted alert (this one cannot be forced on a device). The vibration-only channel was left as it is, on purpose. THE PACKAGE YOU BUILD IS THE ONE HE WILL BE GIVEN if this run and the pictures are right.

YOUR TASK: BUILD THE RELEASE PACKAGE WITH THE SCRIPT AND SHOW THE FOUR THINGS BELOW. You measure and report; you change no code and no tracked file; you NEVER connect to a phone. Every value you type is INVENTED and you say so. Nothing about rebreathers or cells comes from your memory: you type what the screens ask, with invented numbers, and you judge no diving content and no wording. The cloud device has no sound you can hear and no vibrator: what a channel does is read from Android's own records.

THE CHECKOUT, AS IT IS: ${args.checkout} (the main session's own checkout of the merged tree; tools/check.sh has just passed there on this commit). Start every Bash call that touches it with "cd ${args.checkout} &&"; check first "git rev-parse --short HEAD" (${args.commit}) and "git status --short" (empty): if either differs, STOP and report. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH; put its bin folder on PATH for the script); the Android SDK is /home/arnaud/Android/Sdk.

DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: Arnaud has asked that sub-agents never use it.

THE DEVICE. Genymotion Cloud through the genymotion skill (gmsaas is on PATH): Android 16, "gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb k19-device --max-run-duration 150", then "gmsaas instances adbconnect <uuid>". ONE instance, named k19-device. An instance named "demo-android-16" may be listed: IT IS NOT OURS: never touch it. First "adb shell wm dismiss-keyguard" and "adb shell svc power stayon true". ALWAYS STOP THE INSTANCE YOU STARTED, also if something fails or you give up, then "gmsaas instances list", quoted in your report.

YOUR SCRATCH FOLDER, yours alone: ${SP}k19-device (create it): one log per command, and results.md UPDATED AFTER EVERY STEP (a usage limit may cut you: what is in results.md is kept). Point TMPDIR at a folder inside it for the build script. Nothing is written under /tmp. EVERY LONG COMMAND WITH A TIME LIMIT ("timeout 1500 ...").

WHAT TO DO (results.md after each):
1. THE BUILD, BY THE SCRIPT: "tools/build-trip-package.sh <your scratch folder>/package": its whole output, its exit code; the package: its name, size, sha256; "aapt2 dump badging": the version code (larger than 1142) and the version name; "aapt2 dump permissions": the same list as trip-release-package-17.md and NO android.permission.INTERNET; "apksigner verify --print-certs" (the same digest as there). "git status --short" after the script: empty. Copy the package to ${SP}k19-device-package/ (create it) and say its sha256 again.
2. A FRESH INSTALL of the new package (no package before on the device): the disclaimer; a unit of the Sidewinder model (an invented name) with three galvanic cells; a checklist started (Metric); notifications allowed and "adb shell appops set ${PKG} SCHEDULE_EXACT_ALARM allow". ONE END OF A TIMER ON EACH OF THE THREE CHOICES of the settings (sound and vibration; sound only; vibration only), with the application in the background: for each, the channel id of the posted notification, the time of the post against the moment of the end, and ONE word: ON TIME (within 0.3 s), LATE (by how much), WRONG CHANNEL, TWICE or MISSING. THEN "dumpsys notification": the three channels, each with its id, importance, sound, vibration and usage: a table. (Expected, from decision D119 (d): the same as trip-release-package-18.md; the vibration-only channel still has no audio attributes: say what you read, judge nothing.)
3. THE SETTINGS SCREEN SAYS WHAT ANDROID CHANGED (pictures at 100%, and the ones marked (200%) also at the largest text size; English; the last state also in French (FR)): with "Vibration only" in force: on Android's own screen of that channel, "Silent" then "Default": come back to the settings of the application: the lines it shows (200%) (FR) (expected: a sound was given to these alerts; their importance was lowered); with "Sound only" in force, the same on its channel (expected: the importance line only) (200%); "Silent" alone on the channel of "Sound and vibration" (expected: the sound line and the importance line); then each channel set back as far as Android's screen allows: say exactly what "dumpsys notification" reads at the end for each channel and which lines are still shown. One index, pictures/index.md: for each picture its file, the screen, the state, the language, the text size, and ONE LINE on anything that looks wrong (a text cut or squeezed, a line outside the screen, an overlap).
4. THE REFUSAL TO DELETE A CELL IS SEEN (pictures at 100% and 200%): on the unit, correct the installation date of ONE cell to an invented date more than 13 months before today; start a new checklist, type NO millivolts, abort it with an invented reason (its record now points to that cell: trip-release-package-17.md, its part (f), did the same); on the screen of that cell: "Delete the cell", confirm: THE REFUSAL MUST BE IN VIEW, above the navigation bar, with no scroll (a picture right after the confirm); scroll until the refusal is hidden and the button is at the bottom (a picture); "Delete the cell" and confirm AGAIN: the refusal in view again (a picture). The same once for another refused action of the cells if one can be produced without diving knowledge (the removal with a date the screen refuses, for example): a picture; if none can, say so.
5. THE PACKAGE HE HAS, THEN THE NEW ONE OVER IT (on the same device, after "adb uninstall ${PKG}"): install ${args.has} (sha256 ${args.has_sha} expected: check it); the disclaimer, a unit with three galvanic cells, a checklist started, one end of a timer (its channel "timer-end" created by the old package); "adb install -r" of the NEW package (quote "Success"): the unit and the run are kept; "dumpsys notification": the channel "timer-end" line for line as before the update; one end of a timer with the default choice: ON TIME, once. THEN THE OLDER PACKAGE OVER IT: Android must REFUSE it (quote its answer).
6. Stop the instance.

YOUR REPORT (the field "report"; it is saved as a document of the project, so write it whole, in markdown): "Results to read first" (anything wrong, first: an alert MISSING, TWICE or on a WRONG CHANNEL; a refusal outside the screen; a line of the settings that is missing or says a state that "dumpsys" does not show); the checkout; point 1 (the script's output; the package: the path of the copy, size, sha256, version code, version name, signer, permissions); points 2 to 5 with their tables; the index of the pictures and the folder; "NOT SOURCED" and what only his phone can show; what could not be done and why; "gmsaas instances list" after the stop. In the structured answer: package_path, package_sha256, version_code, pictures_folder, anything_wrong (true if any line of "Results to read first" is a fault), instance_stopped, and "stopped" true ONLY if you stopped before the end.`

const A_SCHEMA = { type: 'object', properties: {
  package_path: { type: 'string' }, package_sha256: { type: 'string' }, version_code: { type: 'string' },
  pictures_folder: { type: 'string' }, anything_wrong: { type: 'boolean' }, instance_stopped: { type: 'boolean' }, stopped: { type: 'boolean' }, report: { type: 'string' },
}, required: ['package_path', 'package_sha256', 'version_code', 'pictures_folder', 'anything_wrong', 'instance_stopped', 'stopped', 'report'] }

phase('Device')
const a = await agent(A, { label: 'device:k19', phase: 'Device', agentType: 'device-tester', schema: A_SCHEMA })
return { failures: a ? [] : ['the device-tester returned nothing: LIST THE CLOUD INSTANCES AND STOP k19-device'], a }