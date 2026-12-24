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
  name: 'texts-wave-device-run',
  description: 'One device run of the package built from main after the wave of the texts (decision D124 (e)): the disclaimer of four sentences shown again once after an update, in three languages and two text sizes; the About row; the abort of a checklist with a timer running; one end of a timer. One device-tester.',
  phases: [ { title: 'Device', detail: 'build, two updates, pictures, one timer' } ],
}

// args: { checkout, commit, has_new, has_new_sha, has_old, has_old_sha }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/home/arnaud/.claude/jobs/1e84495a/tmp/'
const PKG = 'io.github.arnauddupuis.universalccrchecklist'

const A = `You are called as the device-tester of this project.

THE SITUATION. Arnaud, the domain expert and the only user so far, has on his phone (a Pixel 8a, Android 16) either the package e231f67 (versionCode 1041) or the package 177dc6a (versionCode 1163), which he was given on 2026-12-23: it is not known which. Since 177dc6a, main gained (decisions D121 to D124 of ${ROOT}/docs/step-7/decisions.md: READ THE FOUR ROWS WHOLE): an "About" row at the end of the settings; THE DISCLAIMER IS NOW FOUR SENTENCES (it was one), with draft translations, and it must be SHOWN AGAIN ONCE to a diver who had accepted the old text, also with "Do not show anymore" ticked; in Spanish, German and Polish the disclaimer screen also shows the notice that the translation was not checked by a human diver; the abort confirmation of a checklist stops the running timers, takes their alerts off and tells the truth when its write fails; five texts were reworded. NOTHING OF IT HAS RUN ON A DEVICE. Your method and your reference are the three runs before: ${ROOT}/docs/step-7/trip-release-package-17.md (every changed screen photographed and indexed), -18.md and -19.md (how a channel is read from "dumpsys notification", how an end of a timer is timed from "dumpsys alarm" and the posted record): READ -17 and -19. THE PACKAGE YOU BUILD IS THE ONE HE WILL BE GIVEN if this run and the pictures are right.

YOUR TASK: BUILD THE RELEASE PACKAGE WITH THE SCRIPT AND SHOW THE POINTS BELOW. You measure and report; you change no code and no tracked file; you NEVER connect to a phone. Every value you type is INVENTED and you say so. Nothing about rebreathers or cells comes from your memory: you type what the screens ask, with invented numbers, and you judge no diving content and no wording. The cloud device has no sound you can hear and no vibrator.

THE CHECKOUT, AS IT IS: ${args.checkout} (the main session's own checkout of main; tools/check.sh has just passed there on this commit). Start every Bash call that touches it with "cd ${args.checkout} &&"; check first "git rev-parse --short HEAD" (${args.commit}) and "git status --short" (empty): if either differs, STOP and report. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH; put its bin folder on PATH for the script); the Android SDK is /home/arnaud/Android/Sdk.

DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: Arnaud has asked that sub-agents never use it.

THE DEVICE. Genymotion Cloud through the genymotion skill (gmsaas is on PATH): Android 16, "gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb texts-device --max-run-duration 150", then "gmsaas instances adbconnect <uuid>". ONE instance, named texts-device. An instance named "demo-android-16" may be listed: IT IS NOT OURS: never touch it. First "adb shell wm dismiss-keyguard" and "adb shell svc power stayon true". ALWAYS STOP THE INSTANCE YOU STARTED, also if something fails or you give up, then "gmsaas instances list", quoted in your report.

YOUR SCRATCH FOLDER, yours alone: ${SP}texts-device (create it): one log per command, and results.md UPDATED AFTER EVERY STEP (a usage limit may cut you: what is in results.md is kept). Point TMPDIR at a folder inside it for the build script. Nothing is written under /tmp. EVERY LONG COMMAND WITH A TIME LIMIT ("timeout 1500 ...").

THE PICTURES: a device of the width of a phone (say its size and density); text size 100%, and where marked (200%) also the largest text size of Android; English, and where marked the phone in French (FR), Spanish (ES), German (DE) or Polish (PL): set the PHONE's language (Android's own settings or "cmd locale"), and say which way. Scroll and take as many pictures as a screen needs so that EVERY line of it is seen. One index, pictures/index.md: for each picture its file, the screen, the state, the language, the text size, and ONE LINE on anything that looks wrong (a text cut or squeezed, a line outside the screen, a button that cannot be reached, an overlap): you report what you see.

WHAT TO DO (results.md after each):
1. THE BUILD, BY THE SCRIPT: "tools/build-trip-package.sh <your scratch folder>/package": its whole output, its exit code; the package: its name, size, sha256; "aapt2 dump badging": the version code (larger than 1163) and the version name; "aapt2 dump permissions": the same list as trip-release-package-19.md and NO android.permission.INTERNET; "apksigner verify --print-certs" (the same digest as there). "git status --short" after the script: empty. Copy the package to ${SP}texts-device-package/ (create it) and say its sha256 again.
2. THE UPDATE OVER 177dc6a: install ${args.has_new} (sha256 ${args.has_new_sha} expected: check it); its disclaimer (ONE sentence: a picture): tick "Do not show anymore", "Accept"; a unit of the Sidewinder model (an invented name) with three galvanic cells and no date; a checklist started (Metric), an invented location; close the application and open it again: the disclaimer is NOT shown (say so). THEN "adb install -r" of the NEW package (quote "Success"): open it: THE DISCLAIMER MUST BE SHOWN, with its FOUR sentences (pictures (200%): every sentence, the checkbox and "Accept" reachable, by a scroll if needed: say whether a scroll is needed at each size); accept WITHOUT ticking; the unit and the run are kept; close and open again: say whether it is shown (the box was not ticked: it should be); tick and accept; close and open: NOT shown. THEN THE OLDER PACKAGE OVER IT: Android must REFUSE it (quote its answer).
3. THE UPDATE OVER e231f67: "adb uninstall ${PKG}"; install ${args.has_old} (sha256 ${args.has_old_sha} expected); its disclaimer: tick and accept; a unit; a checklist started; "adb install -r" of the NEW package: the disclaimer is shown ONCE with its four sentences; accept with the box ticked; the unit and the run are kept; close and open: not shown.
4. THE DISCLAIMER IN THE OTHER LANGUAGES ("adb shell pm clear ${PKG}" between languages so that it is shown, or untick; say what you did): French (FR) (200%): the four sentences, no notice; Spanish (ES) (200%): the notice that the translation was not checked, above the four sentences, "Accept" reachable; German (DE) and Polish (PL) at 100%: the same. Back to English at the end.
5. THE ABOUT ROW: the settings screen, its last row; the About screen it opens (200%) (FR): the name, the version, the copyright line, the licence, and what else it shows; the way back.
6. AN ABORT WITH A TIMER RUNNING (English): in a checklist, start the timer of the negative check (the first timed step), and while it runs open the menu of the run screen, "Abort", type an invented reason, confirm: the checklist is aborted (a picture of what follows); "dumpsys alarm": NO alarm of the package is left pending (quote); the history: the record of that checklist (pictures: the step of the timer with the time held; whatever warning it shows: report it, judge nothing). The failing write cannot be forced on a device: say so.
7. ONE END OF A TIMER with the default choice, the application in the background: the channel id of the posted notification, the time of the post against the moment of the end, and ONE word: ON TIME (within 0.3 s), LATE (by how much), TWICE or MISSING. "dumpsys notification": the description of the channel(s) the new package created on this FRESH install (quote the description line).
8. Stop the instance.

YOUR REPORT (the field "report"; it is saved as a document of the project, so write it whole, in markdown): "Results to read first" (anything wrong, first: the disclaimer NOT shown after an update, or shown again after it was accepted with the box ticked; a sentence, the checkbox or "Accept" out of reach; the notice missing in Spanish, German or Polish, or present in English or French; an alarm left after the abort; an alert MISSING or TWICE); the checkout; point 1 (the script's output; the package: the path of the copy, size, sha256, version code, version name, signer, permissions); points 2 to 7; the index of the pictures and the folder; what could not be done and why; "gmsaas instances list" after the stop. In the structured answer: package_path, package_sha256, version_code, pictures_folder, anything_wrong (true if any line of "Results to read first" is a fault), instance_stopped, and "stopped" true ONLY if you stopped before the end.`

const A_SCHEMA = { type: 'object', properties: {
  package_path: { type: 'string' }, package_sha256: { type: 'string' }, version_code: { type: 'string' },
  pictures_folder: { type: 'string' }, anything_wrong: { type: 'boolean' }, instance_stopped: { type: 'boolean' }, stopped: { type: 'boolean' }, report: { type: 'string' },
}, required: ['package_path', 'package_sha256', 'version_code', 'pictures_folder', 'anything_wrong', 'instance_stopped', 'stopped', 'report'] }

phase('Device')
const a = await agent(A, { label: 'device:texts', phase: 'Device', agentType: 'device-tester', schema: A_SCHEMA })
return { failures: a ? [] : ['the device-tester returned nothing: LIST THE CLOUD INSTANCES AND STOP texts-device'], a }