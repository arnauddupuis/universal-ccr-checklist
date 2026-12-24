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
  name: 'answers-2026-12-23-device-run',
  description: 'One device run of a package built from main after the rounds of 2026-12-23 (decision D118 (g)): a first device-tester builds the package, installs it over the one on his phone and photographs every screen that changed; a second times the alert cases of K18 and of the settings. Two device-testers, one after the other, each on its own cloud device.',
  phases: [
    { title: 'Package and pictures', detail: 'build, install over e231f67, every changed screen photographed' },
    { title: 'Alerts', detail: 'the cases of K18 and of the end-of-timer choice, timed' },
  ],
}

// args: { checkout, commit, has, has_sha }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/home/arnaud/.claude/jobs/1e84495a/tmp/'
const RV = 'docs/step-7/reviews/answers-2026-12-23/'
const PKG = 'io.github.arnauddupuis.universalccrchecklist'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: Arnaud has asked that sub-agents never use it.`

const SITUATION = `THE SITUATION. Arnaud, the domain expert and the only user so far, has the package e231f67 (versionCode 1041) on his phone (a Pixel 8a, Android 16). On 2026-12-23 six rounds were merged on main (decisions D116 and D118 of ${ROOT}/docs/step-7/decisions.md: READ BOTH ROWS WHOLE): K18 (a stale alert of a stopped timer is cancelled at the join), the cells (a warning when a solid state sensor is entered on a unit; a critical warning for a unit with none of its cells entered; levels of one reading out of order refused in the editor of the levels), the record (a checklist aborted before any reading records the age warning of a cell), the settings (the end of a timer: one choice among sound and vibration, sound only, vibration only, each on its own notification channel; the delay of the offer to redo the positive check, 1 to 24 hours or off), the content round (the second column of the linearity worksheet, "/ .21", now shows its values with 2 decimals, cut; two rows of the Sidewinder list reworded). NOTHING OF IT HAS RUN ON A DEVICE. No package is given to him before the main session has LOOKED at pictures of every screen that changed, on a device of the width of a phone (decisions D72 to D74).`

const COMMON = (name) => `You measure and report; you change no code and no tracked file; you NEVER connect to a phone. Every value you type is INVENTED and you say so. Nothing about rebreathers or cells comes from your memory: you type what the screens ask, with invented numbers, and you judge no diving content. The cloud device has no sound you can hear and no vibrator: what a channel does is read from Android's own records ("dumpsys notification" for the channels and the posted notifications, "dumpsys alarm" for the alarms).

THE CHECKOUT, AS IT IS: ${args.checkout} (the main session's own checkout of the merged tree; tools/check.sh passed there on this tree). Start every Bash call that touches it with "cd ${args.checkout} &&"; check first "git rev-parse --short HEAD" (${args.commit}) and "git status --short" (empty): if either differs, STOP and report. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH; put its bin folder on PATH for a script that asks for it); the Android SDK is /home/arnaud/Android/Sdk.

${NO_ADVISOR}

THE DEVICE. Genymotion Cloud through the genymotion skill (gmsaas is on PATH): Android 16, "gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb ${name} --max-run-duration 180", then "gmsaas instances adbconnect <uuid>". ONE instance, named ${name}. An instance named "demo-android-16" may be listed: IT IS NOT OURS: never touch it. First "adb shell wm dismiss-keyguard" and "adb shell svc power stayon true". ALWAYS STOP THE INSTANCE YOU STARTED, also if something fails or you give up, then "gmsaas instances list", quoted in your report.

YOUR SCRATCH FOLDER, yours alone: ${SP}${name} (create it): one log per command, and results.md UPDATED AFTER EVERY STEP (a usage limit may cut you: what is in results.md is kept). Nothing is written under /tmp. THE METHOD OF THE RUNS BEFORE is in ${ROOT}/docs/step-7/trip-release-package-15.md and trip-release-package-16.md (how an end of a timer is timed against its moment, the alarm ids of "dumpsys alarm", its "Removal history", the signs of an alert, a swipe from the recents and a force-stop) and in ${ROOT}/docs/step-7/trip-device-pictures.md (how every screen of a run was photographed and indexed): READ THEM FIRST; their helper scripts are gone: write your own. EVERY LONG COMMAND WITH A TIME LIMIT ("timeout 900 ..."), never a command you wait on without one.`

const A = `You are called as the device-tester of this project.

${SITUATION}

YOUR TASK: BUILD THE RELEASE PACKAGE WITH THE SCRIPT, INSTALL IT OVER THE PACKAGE HE HAS, AND PHOTOGRAPH EVERY SCREEN THAT CHANGED. ${COMMON('answers-device-a')}

WHAT TO DO (results.md after each):
1. THE BUILD, BY THE SCRIPT: "tools/build-trip-package.sh <your scratch folder>/package": its whole output, its exit code; the package: its name, size, sha256; "aapt2 dump badging": the version code (larger than 1041) and the version name; "aapt2 dump permissions": the same list as ${ROOT}/docs/step-7/trip-release-package-16.md and NO android.permission.INTERNET; "apksigner verify --print-certs" (the same digest as there). "git status --short" after the script: empty.
2. THE PACKAGE HE HAS, THEN THE NEW ONE OVER IT: install ${args.has} (sha256 ${args.has_sha} expected: check it); the disclaimer; a unit of the Sidewinder model (an invented name) with three galvanic cells and no date; a checklist started (Metric), an invented location, a few steps ticked, the millivolts in air typed for the three cells (invented); notifications allowed and "adb shell appops set ${PKG} SCHEDULE_EXACT_ALARM allow" (leave and come back). THEN "adb install -r" of the NEW package (quote "Success"): the unit and the run are kept, the run opens where it was. THEN THE OLDER PACKAGE OVER IT: Android must REFUSE it (quote its answer).
3. THE PICTURES. A device of the width of a phone (say its size and density); each picture at the text size 100%, and the ones marked (200%) also at the largest text size of Android; English, and the ones marked (FR) also with the phone in French. Scroll and take as many pictures as a screen needs so that EVERY line of it is seen. One index, pictures/index.md: for each picture its file, the screen, the state, the language, the text size, and ONE LINE on anything that looks wrong (a text cut or squeezed, a line outside the screen, a control that cannot be reached, an overlap, a unit or a value missing): you report what you see and judge no wording.
   (a) THE SETTINGS SCREEN, whole (200%) (FR): the new section of the end of a timer with each of its three choices chosen in turn; the line it shows when Android has silenced the alerts (turn the sound, then the vibration, then both off for the chosen channel in Android's settings of the application's notifications, come back: a picture of each; turn them on again: the line goes); the new section of the delay of the offer to redo the positive check: nothing set, 1 hour, 24 hours, "off", and what it shows for a value it refuses (25, 0, a decimal, letters).
   (b) THE CELLS (200%) (FR): the form of a cell with the solid state sensor type chosen on the Sidewinder unit (the warning), before and after it is saved; the screen of that cell; the screen of the unit with that cell; the same form with a galvanic type (no warning).
   (c) A UNIT WITH NONE OF ITS CELLS ENTERED (200%) (FR): create a second unit and enter no cell: the home screen (its card with the critical warning) and the screen of the unit; then enter ONE cell: both screens again (what they show now is "as before the round": a picture, no judgement).
   (d) THE EDITOR OF THE LEVELS (200%) (FR): the levels of the millivolts in air of the galvanic type; an edit that puts one out of order (type the warning level below the critical one, with invented numbers taken from what the screen shows): the message of the refusal; an edit to a number EQUAL to its neighbour: accepted (a picture), then set back.
   (e) THE WORKSHEET (200%) (FR): in a run of the Sidewinder list, the linearity worksheet with the millivolts in air typed for the three cells: its second column, "/ .21", with its values (they must show 2 decimals); then with the millivolts in oxygen typed too (the fourth column); the two reworded rows of the list (the step of the millivolts in air and the step of the oxygen flush: their words).
   (f) AN ABORT BEFORE ANY READING: on the first unit, correct the installation date of ONE cell to an invented date more than 13 months before today (so that the screen shows an age warning for it at the step "Check age of sensors"; say what the screen shows), start a new checklist, type NO millivolts, abort it with an invented reason; the history: the record of that checklist, whole (the age warning of that cell is in it; nothing for the two other cells); then, on the unit: delete one of the two OTHER cells (it must be allowed) and try to delete the old one (say what the screen answers).
4. Copy the package to ${SP}answers-device-package/ (create it) under the name universal-ccr-checklist-trip-<the 7 characters of the commit>.apk, and say its sha256 again.
5. Stop the instance.

YOUR REPORT (the field "report"; it is saved as a document of the project, so write it whole, in markdown): "Results to read first" (anything wrong, first); the checkout; point 1 (the script's output; the package: the path of the copy, size, sha256, version code, version name, signer, permissions); point 2 (each install and Android's answer); point 3: the index of the pictures with its one-line remarks, screen by screen, and the folder; what could not be done and why; "gmsaas instances list" after the stop. In the structured answer: package_path, package_sha256, version_code, pictures_folder, and "stopped" true ONLY if you stopped before the end.`

const A_SCHEMA = { type: 'object', properties: {
  package_path: { type: 'string' }, package_sha256: { type: 'string' }, version_code: { type: 'string' },
  pictures_folder: { type: 'string' }, instance_stopped: { type: 'boolean' }, stopped: { type: 'boolean' }, report: { type: 'string' },
}, required: ['package_path', 'package_sha256', 'version_code', 'pictures_folder', 'instance_stopped', 'stopped', 'report'] }

const B = (a) => `You are called as the device-tester of this project.

${SITUATION}

A first device-tester has built the release package from ${args.commit} and photographed the screens: the package is ${a.package_path} (sha256 ${a.package_sha256}, versionCode ${a.version_code}: check the sha256 before you install it; if the file is missing or differs, STOP and report). YOUR TASK: TIME THE ALERTS OF THE TIMERS WITH THAT PACKAGE: the cases of the round K18 and the cases of the choice of the end of a timer. You build nothing. ${COMMON('answers-device-b')}

THE CASES ARE WRITTEN BY THE REVIEWERS: READ ${ROOT}/docs/step-7/reviews/m5/round-k18-review.md, "FOR THE DEVICE TESTER" (five cases) and ${ROOT}/${RV}round-1c-settings-review.md, "FOR THE DEVICE TESTER" (ten cases), with ${ROOT}/docs/step-7/cell-reminders.md, section 7.

WHAT TO DO (results.md after each):
1. SET UP: install ${args.has} first (sha256 ${args.has_sha}), the disclaimer, a unit of the Sidewinder model with three galvanic cells and no date, notifications allowed and "adb shell appops set ${PKG} SCHEDULE_EXACT_ALARM allow"; a checklist started; then "adb install -r" of the new package (quote "Success"). "dumpsys notification": the channels of the application, each with its id, its importance, its sound and its vibration: quote them (the case 10 of the settings: the channel of the package before is unchanged by the update).
2. THE TEN CASES OF THE SETTINGS, in the order of the review, each as it is written there. For each: the choice in force, the channel id of the pending alarm and of the posted notification, the time of the post against the moment of the end, the alarm ids before and after each opening, the "Removal history", and ONE word: AS EXPECTED, LATE (by how much), WRONG CHANNEL, TWICE, or MISSING. What only a real phone can show (a vibration felt, a sound heard) is said so, not guessed. The offer to redo the positive check (case 9): move the clock of the device if the case needs hours ("adb shell" commands that set the time: say exactly what you did and set the automatic time back at the end); if the clock cannot be moved on this device, say so and do what can be done.
3. THE FIVE CASES OF K18, each as it is written in its review, with the same measures.
4. THE REAL SEQUENCE ONCE MORE, with the default choice, in front: the three timed steps of the Sidewinder list, each notification left in the shade: each ALERTED once, on time.
5. Stop the instance.

Anything MISSING, TWICE or on a WRONG CHANNEL: SAY IT FIRST.

YOUR REPORT (the field "report"; it is saved as a document of the project, so write it whole, in markdown): "Results to read first"; the set up and the channels; a table of the ten cases and a table of the five, one line per run with its measures and its word; point 4; "NOT SOURCED" and what only his phone can show; what could not be done and why; "gmsaas instances list" after the stop. "stopped" true ONLY if you stopped before the end.`

const B_SCHEMA = { type: 'object', properties: {
  anything_missing_twice_or_wrong_channel: { type: 'boolean' }, instance_stopped: { type: 'boolean' }, stopped: { type: 'boolean' }, report: { type: 'string' },
}, required: ['anything_missing_twice_or_wrong_channel', 'instance_stopped', 'stopped', 'report'] }

phase('Package and pictures')
const a = await agent(A, { label: 'device:package-and-pictures', phase: 'Package and pictures', agentType: 'device-tester', schema: A_SCHEMA })
if (!a) return { failures: ['the first device-tester returned nothing: LIST THE CLOUD INSTANCES AND STOP answers-device-a'], a: null, b: null }
log(`device A: package ${a.package_path} (versionCode ${a.version_code}), instance stopped: ${a.instance_stopped}, stopped: ${a.stopped}`)
if (a.stopped || !a.package_path) return { failures: ['the first device-tester stopped before the end'], a, b: null }
phase('Alerts')
const b = await agent(B(a), { label: 'device:alerts', phase: 'Alerts', agentType: 'device-tester', schema: B_SCHEMA })
return { failures: b ? [] : ['the second device-tester returned nothing: LIST THE CLOUD INSTANCES AND STOP answers-device-b'], a, b }