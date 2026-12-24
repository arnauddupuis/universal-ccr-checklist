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
  name: 'trip-device-look-at-200-percent',
  description: 'The trip build: one device-tester looks by hand at the run screen of the installed release package at 200% text on an Android 16 cloud device, to settle why the outcomes test could not reach a row at that size (a list cut by the bottom of the screen, or a test that scrolls too early). On Opus 5.5; it stops the instance it started.',
  phases: [{ title: 'Look', detail: 'a Sidewinder run at 200% text, scrolled to its end by hand' }],
}

// args: { checkout, commit, apk }

const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const PROMPT = `You are called as the device-tester of this project.

THE SITUATION. Arnaud, the domain expert and the only user so far, leaves on a dive trip on Sunday 2026-12-13 and will run the Sidewinder checklist in this application on his own phone, a Pixel 8a on Android 16. The release-mode package of the trip build is built and was seen to start on a device (docs/step-7/trip-release-package.md); the integration tests passed on a device at the normal text size (docs/step-7/trip-device-run.md). ONE THING IS NOT SETTLED (decision D71 (c) of docs/step-7/decisions.md): with the text of the phone at 200% ("adb shell settings put system font_scale 2.0"), integration_test/outcomes_test.dart stops at row R13 of the Sidewinder list, twice the same way: the test asks the list to bring the box of that step into view, and the box stays 54 logical pixels BELOW THE BOTTOM OF THE SCREEN (a tap at Offset(48.0, 948.0) on a logical screen of 414.5 x 894.5). The picture taken then is docs/step-7/trip-device-run/outcomes-200-percent-stuck-at-R13.png (look at it). TWO EXPLANATIONS, which ask for opposite things: (A) THE APPLICATION: at that text size the scrolling list of the run screen is laid out taller than what is left of the screen under the bar (the title wraps on two lines and the progress "4 / 34" sits under it), so that its bottom runs past the bottom of the screen: then whatever is at the very end of the list, THE BIG BUTTON THAT COMPLETES A CHECKLIST among it, would be cut or out of reach for a diver who uses the largest text; or the list runs under the navigation bar of Android (the application is drawn edge to edge on Android 16). (B) THE TEST: the list is right, and something made it move after the test scrolled (a line that appears under a field when the field is left, a keyboard that closes), so that the box slid down between the scroll and the tap: then a diver simply scrolls, and nothing is wrong on the phone. YOU SETTLE IT BY LOOKING, by hand, at the installed application.

THE CHECKOUT (read only; you build nothing and change no file): ${args.checkout}, detached at ${args.commit}. THE PACKAGE TO INSTALL: ${args.apk} (the release-mode package of the trip build; check its sha256 against docs/step-7/trip-release-package.md). The Android SDK is /home/arnaud/Android/Sdk (adb in platform-tools).

DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it.

THE DEVICE. Genymotion Cloud through the genymotion skill (gmsaas is on PATH): Android 16, "gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb trip-dt-look", then "gmsaas instances adbconnect <uuid>". ONE instance, named trip-dt-look. An instance named "demo-android-16" may be listed: IT IS NOT OURS: never touch it. First "adb shell wm dismiss-keyguard" and "adb shell svc power stayon true". ALWAYS STOP THE INSTANCE YOU STARTED, also if something fails or you give up, then "gmsaas instances list", quoted in your report. If you are about to run out of time, stop the instance FIRST.

YOUR SCRATCH FOLDER, yours alone: ${SP}dt-trip-look (create it): every screenshot ("adb exec-out screencap -p"), every dump ("adb shell uiautomator dump", pulled) and a progress.md updated after each step. Helpers that parse a dump and tap a text were left by the tester before you in ${SP}dt-trip-package/ (ui.py, dump.sh): read them and copy what helps. Nothing else is written under /tmp.

NOTHING FROM MEMORY about rebreathers, cells or limits: you judge no diving content. Every value you type is INVENTED and you say so (take the invented readings that integration_test/outcomes_test.dart names as its fixtures, so that the run has no surprise).

WHAT TO DO, through the screens of the application, with adb taps, text input and swipes, reading each screen with a uiautomator dump (the bounds of each node are in physical pixels; the screen is 570 x 1230 physical, 220 dpi: say the scale you use):
1. AT THE NORMAL TEXT SIZE (font_scale 1.0): install the package, start it, accept the disclaimer, add a unit of the Sidewinder model (an invented name), enter its three cells (the form of a cell asks for a type and dates: choose the galvanic type and an installation date before today; what the form asks is read from the screen), and start the "Predive Checklist" from the screen of the unit; the application asks Metric or Imperial first: choose Metric. You are on the run screen. Take a screenshot and a dump: the bar, the progress, the first rows.
2. Scroll to the very END of the list (swipes, until two dumps in a row show the same last nodes): a screenshot and a dump: THE LAST ELEMENT OF THE LIST (the big button whose text is the question that asks whether everything was checked): its bounds against the bottom of the screen (1230) and against the top of the navigation bar of Android (read its top from the screenshot or from "adb shell dumpsys window" insets): is the button whole, above the navigation bar, with room to touch it.
3. NOW AT 200%: "adb shell settings put system font_scale 2.0" (read it back). The run is still in progress; if the application was restarted by the change, open it again: the run in progress opens by itself after the disclaimer. Do steps 1 (the picture of the top) and 2 (the END of the list) again at this size: the bounds of the last element against the bottom of the screen and the navigation bar. Then, at this size: the bounds of the list itself if the dump gives a scrollable node (its bottom against the screen), and for THREE rows in the middle of the list (among them the row of step 13 of the picture, whose text speaks of the oxygen percentage, and the first row after the worksheet of the readings in air): can each be brought WHOLE onto the screen by swiping (its box and its text), and touched (touch the box of one step: does its state change: read it back in a dump).
4. THE MOVE THAT THE TEST MAY HAVE MET, at 200%: on the worksheet row of the readings in air (three fields, one per cell), type an invented reading in the first field, then, WITHOUT closing the keyboard yourself, take a dump (where is the box of the NEXT step), then leave the field (tap on a text of the list or press the back key once to close the keyboard) and take a dump again: did what is below the field move, and by how much; what appeared under the field or under the table.
5. Put font_scale back to 1.0 and read it back. Cancel the run from the menu of the bar if that is simple (so that nothing is left in progress); say what is left on the device. Stop the instance.

YOUR REPORT: the answer first, in two lines: (A), (B), both, or neither, with the one measurement that shows it; then each numbered step with what you did, the bounds you read (quoted from the dumps) and the paths of the pictures; "WHAT A DIVER WHO USES THE LARGEST TEXT WOULD MEET" (facts only); anything else on these screens that looked wrong (a text cut, a control under the navigation bar, a button that cannot be reached), without correcting anything; what you could not do and why; the instance stopped, with the output of "gmsaas instances list"; "Questions for Arnaud": none expected.`

phase('Look')
const look = await agent(PROMPT, { label: 'device-tester: the run screen at 200% text on the installed package, by hand', phase: 'Look', agentType: 'device-tester' })
return { look }
