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
  name: 'm4-wave-1-device-probe',
  description: 'Milestone M4, first wave: one device-tester runs the two-phase probe of the restart on an Android 16 Genymotion Cloud device (is the alarm of a scheduled notification set again after adb reboot, before the application is launched)',
  phases: [
    { title: 'Device probe', detail: 'one device-tester, one cloud device, stopped at the end' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const CHECKOUT = ROOT + '/.claude/worktrees/device-m4w1'
const OUT = '/tmp/claude-1000/s/255942815893/scratchpad/device-m4w1'

const PROMPT = `You are called as the device-tester of this project, for milestone M4, "Units, cells, settings", after its first wave. This is NOT the device test of the gate of M4: it is a probe, whose result is a fact for the wave that will write the scheduler of the cell notifications. A finding ("the alarm is not there after the restart") is a result to report, not a failure to work around.

DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.

WHAT YOUR PERSONA ASKS FOR:
- The tests to run: integration_test/cell_notification_test.dart, in the two phases described below. No other test.
- The milestone: M4.
- The devices: ONE Genymotion Cloud instance of Android 16, started new from the recipe that REQUIREMENTS.md, "Tooling", gives for Android 16. No other device. No instance was running when you were launched ("gmsaas instances list" was empty).
- The checkout to test, as it is: ${CHECKOUT} (a detached checkout of main at 38af50e). Run every command from that folder. Change no file of it; "flutter pub get" and the build folders are fine.
- The result files: ${OUT}/ (every log, alarm-before.txt, alarm-after.txt, the logcat extracts, the output of each command of the steps, one file per step is best). Write nothing else under /tmp, and nothing in ${ROOT} outside your checkout. /tmp is a memory disk with a quota: keep no copy of the project there.
- The file where you note the devices you start: ${OUT}/devices-started.txt (the UUID and the name of the instance, written as soon as it is started, and "stopped" added when it is stopped).
Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

THE STEPS are in ${ROOT}/docs/step-7/reviews/m4/correction-report-c-notifications.md, section "8. The device probe of the restart", "The steps, for the device-tester", steps 0 to 8, with its list "What only a device can settle". Read that section whole and follow it, WITH THESE THREE CORRECTIONS, which a reviewer made afterwards (${ROOT}/docs/step-7/reviews/m4/correction-review-c-notifications.md, findings S2 and S3):
(1) Step 4. The package that "flutter test" installed is the integration-test build: its Dart entry point waits for the Flutter tool. Launched from the launcher with monkey it shows a blank screen and runs nothing of the test. So do not wait for "the first screen": launch it, wait about 5 seconds, then send KEYCODE_HOME. Keep the check that "stopped=false" is printed before the reboot; if it is not, record what is printed, and say so, then go on to the reboot all the same (the result with a stopped package is also a fact worth having). Record also whether the process of the application is still alive after the launch ("adb shell pidof <package>").
(2) Step 6. Record whether "dumpsys alarm" on Android 16 prints the request code of the PendingIntent at all. If it does not, identify the alarm by its package, its type and its time, and say so.
(3) Steps 3 and 6. Record whether "dumpsys alarm" prints the time of the alarm as epoch milliseconds or as a date. If as a date, compare it with the "<day> 09:00 in <zone>" that the probe printed, not with the number of milliseconds.
ALSO RECORD, since only a device can settle them: whether the cloud instance survived "adb reboot" and how you reconnected; the lines of logcat that show the boot receiver of the plugin (or that nothing shows it); whether the POST_NOTIFICATIONS permission was granted ("permitted true" or "permitted false" in the probe line) and what "adb shell dumpsys package <package>" says of it. If the alarm is NOT there after the restart with the package in the state "stopped=false", and you still have the instance, you may run ONE more variant to narrow the cause, of your choice among: wait two more minutes and read "dumpsys alarm" again; or read the shared preferences of the plugin again to see whether its storage still holds the entry. Do not improvise beyond that.

ALWAYS: stop the cloud instance you started, also when a step fails or a command hangs, and verify with "gmsaas instances list" that it is gone before you report. Put a time limit on every command that can hang (timeout).

REPORT, in markdown: the instance (recipe, UUID, Android version as "adb shell getprop ro.build.version.release" and "ro.build.version.sdk" print them); each step, one by one, with the command, what it printed (the lines that matter, quoted), and what it means; then a section "What the device settled", answering one by one the points of "What only a device can settle" of the steps and the points added above, each with the evidence or "not settled, because ..."; a section "Result" in one sentence: after "adb reboot" and before any launch of the application, the alarm of the scheduled notification WAS / WAS NOT there (and in which state the package was); the last output of "gmsaas instances list"; "What I did not do"; "Questions for Arnaud" (a diving question only, or "none").
`

const SCHEMA = {
  type: 'object',
  properties: {
    instance_uuid: { type: 'string' },
    instance_stopped: { type: 'boolean', description: 'true when gmsaas instances list no longer shows the instance' },
    alarm_present_after_reboot: { type: 'string', description: 'yes, no, or not settled' },
    report: { type: 'string', description: 'the whole report, in markdown' },
  },
  required: ['instance_stopped', 'alarm_present_after_reboot', 'report'],
}

phase('Device probe')
const r = await agent(PROMPT, { label: 'device-tester: the probe of the restart on Android 16', phase: 'Device probe', agentType: 'device-tester', schema: SCHEMA })
return { r }
