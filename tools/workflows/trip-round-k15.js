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
  name: 'trip-round-k15',
  description: 'An end of a timer alerts about five seconds late when the application is brought to the front in the last second before the end (decision D107 (b)): the run sets the alert of a running timer again when it is read, by a cancel and a new alarm, and Android delays an alarm set less than five seconds ahead. One implementer, one reviewer, then one device-tester that builds the package, installs it over the package before and times that case. Three agents on Opus 5.5.',
  phases: [
    { title: 'Round', detail: 'an alert already pending for the same moment is left alone' },
    { title: 'Review', detail: 'one reviewer on the branch' },
    { title: 'Package', detail: 'the new release package, the late case timed, the real sequence once more' },
  ],
}

// args: { main, has }   main: the commit of main the round is cut from; has: the path of the package before (the one Arnaud was given last)

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const M5 = 'docs/step-7/reviews/m5/'
const PKG = 'io.github.arnauddupuis.universalccrchecklist'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const SITUATION = `THE SITUATION. Arnaud, the domain expert and the only user so far, is on a dive trip and uses the application on his phone (Android 16) before his dives. The alert at the end of a timed test is a NOTIFICATION set as an exact alarm, and nothing else sounds or vibrates (REQUIREMENTS.md line 92: "End of a timer: the application shows it, vibrates and plays a sound… The phone also alerts when the application is in the background or the phone is locked."). The package he was given last (${args.has}; the code of main) corrects the end of a timer that Android 16 silenced (decisions D103 to D107 of docs/step-7/decisions.md). Its device run (docs/step-7/trip-release-package-13.md, "SAID FIRST" and point V6: READ THEM) found one fault that is NOT from those rounds: WHEN THE APPLICATION IS BROUGHT TO THE FRONT 0.6 TO 1.0 SECOND BEFORE A TIMER ENDS, THE ALERT COMES 4.3 TO 4.6 SECONDS LATE (3 of 3 times): Android's record of the alarms shows that the application CANCELLED the pending alarms of the end (the notification and the summary of its group) 0.2 s after it came to the front and SET THEM AGAIN, and this Android gives an alarm set less than five seconds ahead a minimum delay of five seconds ("min_futurity=+5s0ms" in "dumpsys alarm"); the notification was then posted 5.02 s after the cancel. The screen shows "Time reached" on time; the sound comes late. Decision D107 (b) keeps it for this round, K15.`

const SPEC = `WHAT IS BUILT (decision D107 (b)):
(a) FIND THE PATH FIRST, in the code, and say it with files and lines: what sets the alert of a RUNNING timer again when the application comes back to the front or the run is read again (candidates: lib/ui/run/run_join.dart, "settle", which calls alerts.scheduleEnd for every running timer; lib/ui/run/parts/timed_step_part.dart at a return to the front; lib/startup/timer_alerts_wiring.dart: scheduleEnd, and what it does on the phone: a cancel of the key, then a new exact alarm; lib/platform/notifications: what "schedule" and "scheduleExact" do under a key that is already pending). Say WHY the alert is set again there (what it protects: a process that was killed, an alarm lost by a force-stop, a permission that changed, a content that changed), so that the correction keeps that protection.
(b) AN ALERT THAT IS ALREADY PENDING FOR THE SAME MOMENT IS LEFT ALONE: when the end of a running timer is asked again and the phone already holds, pending under the key of that timer, an alert for the SAME moment, in the same way of scheduling that would be asked now, with the same content (title, text, what it opens), NOTHING is cancelled and nothing is set again, for the notification and for the summary of its group; the answer to the caller is what it would have been (exact or inexact, as the phone can do now). In every other case (nothing pending under the key; another moment: "Run again", a restart; the way of scheduling changed because the diver gave or took the exact alarms; another content: the language changed) the alert is set as today. WHERE it is decided is yours: say it and why (the platform layer knows, since K14, the moment of a pending notification through its payload: lib/platform/notifications/notification_groups.dart; the callers and the meaning of the interface Notifications should not change; if the interface must say more, say what FIRST). NOTHING ABOUT ANDROID FROM MEMORY: a sentence about Android or the plugin is taken from docs/step-7/k14-research.md, docs/step-7/trip-release-package-13.md (the tester's records), the reviews of K14 to K14c, or the source of the plugin on this machine (~/.pub-cache/hosted/pub.dev/flutter_local_notifications-23.0.4/), with the file and line; what none says is "not sourced" and goes to the device tester.
(c) AN END NEARER THAN ANDROID'S MINIMUM WITH NOTHING PENDING (a run joined after its process was killed, a few seconds before the end of a timer whose alarm is no longer there): today the new alarm comes late by what is missing to five seconds. Say what the code does in that case and what you recommend; BUILD IT ONLY IF it is small and cannot lose or double an alert (for instance: the application is in front, so it posts the alert itself at the end with "show", and schedules no alarm for it); if it is not small, report it and build nothing for it.
TESTS (a controlled clock; the fake of the timer alerts and the fake notifications; through the real wiring where a test of the wiring exists: test/startup/**, test/ui/run/**, test/platform/notifications/**): a timer running with its alert pending; the run is read again (the join) and the application comes back to the front, 30 s before the end, 3 s before, 0.5 s before: NO cancel and NO new schedule reach the phone (count the calls), the pending alert and its summary are untouched; then the end: the alert fires once. The cases that must still set it: nothing pending (a killed process): scheduled; "Run again": the old moment replaced; the exact alarms taken away then given back: set again in the new way; the language changed: set again with the new words. The summary of the group: not cancelled nor moved by a join. FAULTS (each must fail a test; quote what it printed): the alert always set again (today's code); the alert never set again when a key is pending whatever its moment ("Run again" would keep the old end); the content not compared.
NOT IN THIS ROUND: the groups and their summaries (K14); the cooldown of Android; a text; a permission; the manifest.`

const FIX = `You are called as the implementer of this project, for ONE SMALL ROUND, K15 (decision D107 (b) of docs/step-7/decisions.md: read D103 to D107 whole).

You work in a NEW git worktree of your own, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel", "git branch --show-current" and that ${args.main} is an ancestor of your HEAD. A new worktree has no packages and no generated code: tools/check.sh makes them (run it once before any change, and report its exit code; never two at the same time, and change no file while one runs). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}trip-k15 (create it). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. At most ONE copy of the project in it; delete the whole copy at the end.

${SITUATION}

RULES THAT HOLD: those of the rounds before, word for word: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (commits on your branch only, new commits, no git command that rewrites a file; COMMIT AS SOON AS A LETTER STANDS; THE SEAMS are not changed in signature or meaning; the wall tests never loosened; an existing test corrected in its wrong lines only, each listed with its reason; tools/check.sh at exit 0 on your last commit with a clean tree). You change no content sheet, no rule, no text, no value that a run records. BEFORE YOU BUILD ON A SENTENCE OF THIS BRIEF ABOUT WHAT THE CODE DOES, VERIFY IT IN THE CODE; if one is false, say it FIRST and build what the letter wants.

YOUR FILES: lib/startup/timer_alerts_wiring.dart; lib/platform/notifications/**; lib/ui/run/run_join.dart only if the path of letter (a) asks for it (say why FIRST); the tests that the letters name and those that follow (each changed line listed with its reason); docs/step-7/cell-reminders.md or the doc comments, where they would now say something false.

${SPEC}

Final report: tools/check.sh (before any change; on your last commit: last lines, exit code); your worktree, your branch, your commits; git status --short; "GIT_OPTIONAL_LOCKS=0 git diff --stat ${args.main} HEAD" whole; a sentence of the brief that the code proved false, FIRST; letter (a): the path, with files and lines, and why the alert is set again there; letters (b) and (c): done (commit, tests, each fault and what it printed) or not done and why; "NOT SOURCED"; "FOR THE DEVICE TESTER"; "Decisions taken"; "What I did not do"; "Questions for Arnaud": none is expected. In the structured answer, end_commit is the SHORT hash (7 characters) of your last commit, and "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const REVIEW = (fix) => `You are called as the reviewer of this project.

You read ONE SMALL ROUND, K15. ${SITUATION}

If you say "merge", this commit becomes the next package that Arnaud installs during his trip. THE ALERT OF A TIMER IS WHAT A DIVER RELIES ON: say "do not merge yet" for anything that could make an end of a timer NOT alert, alert twice, alert for a moment that is no longer the end (an old alarm kept after "Run again", after a stop, after the closing of a run), or keep an alert that should have been set again (the exact alarms given back, a killed process); everything else goes under "Should be corrected" (later).

Commit to read: ${fix.end_commit} (branch ${fix.branch}, cut from main at ${args.main}); the round is "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${fix.end_commit}". YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first (never two at the same time); report its last lines, its exit code, and git status --short before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file of the checkout beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-trip-k15 (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. At most one copy of the project; delete the whole copy at the end. You start no device. NOTHING ABOUT ANDROID FROM MEMORY (the sources named in the letters; what none says goes to the device tester). A point of engineering is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${SPEC}

YOUR LENS: (1) THE PATH of letter (a): is it the one the implementer says (follow it yourself from the return to the front and from a read of the run to the phone)? Is there ANOTHER path that cancels and sets again an alert of a running timer (the timed step part; the wiring at a refresh; the platform layer at its start; the scheduler of the reminders does the same for a reminder: is a reminder touched by this round, and should it be)? (2) EVERY CASE, by your own probes with a controlled clock, through the real wiring on the fake notifications: a join 30 s, 3 s, 0.5 s before the end, at the end, 1 s after it; two timers running; "Run again" then a join; "Stop" then a join; the closing of a run then a new run; the exact alarms refused then allowed, and the reverse, then a join; the language changed, then a join; the process killed (a new wiring on a phone that still holds the alarm; on a phone that lost it): for each: the calls that reach the phone and what is pending afterwards; then the end: one alert, at the right moment, with the right words. THE QUESTION THAT DECIDES: can an alert now stay pending for a moment that is no longer the end, or be missing when it should be there? (3) Letter (c): what was built or left, and whether a diver can lose or double an alert by it. (4) THE ROUNDS K14 TO K14c ARE UNTOUCHED in what they hold (their tests pass unchanged; the summary of a group is still never cancelled while a child is shown or due). (5) NOTHING ELSE CHANGED: every hunk belongs to a letter; no seam; every changed line of an existing test with its reason; none weakened. (6) Six faults of your own in what the round changed; for each, which test fails, or none.

Your report: tools/check.sh; your lens point by point, with the evidence; "Must be corrected before the merge"; "Should be corrected" (later); "FOR THE DEVICE TESTER"; "Questions for Arnaud" (or "none"); your verdict. In the structured answer, verdict is "merge" or "do not merge yet", and report is your whole report.

THE REPORT OF THE IMPLEMENTER:
${fix.report}`

const PACKAGE = (fix, rv) => `You are called as the device-tester of this project.

${SITUATION}

The round K15 is finished and reviewed: the commit ${fix.end_commit} of the branch ${fix.branch} becomes the next package. What it changes: when the end of a running timer is asked again (the application comes back to the front, the run is read again) and the phone already holds its alert for the same moment, nothing is cancelled and nothing is set again. YOUR TASK: BUILD THE RELEASE PACKAGE FROM THAT COMMIT, INSTALL IT OVER THE PACKAGE BEFORE ON A CLOUD DEVICE, AND TIME THE CASES BELOW. You measure and report; you change no code; you NEVER connect to a phone. Every value you type is INVENTED and you say so. This device has no sound you can hear and no vibrator: everything is read from Android's own records.

THE CHECKOUT TO BUILD, AS IT IS: ${fix.worktree} (the worktree of the round; its implementer has finished; tools/check.sh passed on ${fix.end_commit} in it). Start every Bash call that touches it with "cd ${fix.worktree} &&"; check first "git rev-parse --short HEAD" (${fix.end_commit}) and "git status --short" (empty): if either differs, STOP and report. You change no file of it. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH); the Android SDK is /home/arnaud/Android/Sdk.

${NO_ADVISOR}

THE DEVICE. Genymotion Cloud through the genymotion skill (gmsaas is on PATH): Android 16, "gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb k15-verify --max-run-duration 120", then "gmsaas instances adbconnect <uuid>". ONE instance, named k15-verify. An instance named "demo-android-16" may be listed: IT IS NOT OURS: never touch it. First "adb shell wm dismiss-keyguard" and "adb shell svc power stayon true". ALWAYS STOP THE INSTANCE YOU STARTED, also if something fails or you give up, then "gmsaas instances list", quoted in your report.

YOUR SCRATCH FOLDER, yours alone: ${SP}k15-verify (create it): one log per command, the pictures, and results.md UPDATED AFTER EVERY RUN. YOUR METHOD IS THE ONE OF THE RUN BEFORE: READ ${ROOT}/docs/step-7/trip-release-package-13.md whole (its signs, its table, its point V6 and how it timed a return to the front against the end of a timer: "am start -a android.intent.action.MAIN -c android.intent.category.LAUNCHER", the "Removal history" of "dumpsys alarm") and ${ROOT}/docs/step-7/k14-device-probe.md; the scratch folders of those testers still hold their helpers and capture scripts: ${SP}k14-verify/ and ${SP}k14-notif-probe/ (read, copy what helps, change nothing there). Nothing else is written under /tmp.

WHAT TO DO (results.md after each):
1. BEFORE THE BUILD (decision D70 (a)): generate the checklist files again into your scratch folder ("python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen") and "cmp" each with the file of the same name in assets/checklists/: if one differs, STOP: no build.
2. THE BUILD: "flutter build apk --release". Exit code, last lines, size, sha256; "aapt2 dump badging"; "aapt2 dump permissions": the same list as ${ROOT}/docs/step-7/trip-release-package-13.md and NO android.permission.INTERNET: any difference is said FIRST; "apksigner verify --print-certs" (the same digest). Copy the package to your scratch folder as universal-ccr-checklist-trip-${fix.end_commit}.apk and say its sha256 again.
3. THE PACKAGE BEFORE, THEN THE NEW ONE OVER IT: install ${args.has} (say its sha256: 9451194c3a6da972504510fa9da6fc9cf903cd51841032b3be6c3e84428a7c99 expected); the disclaimer; a unit of the Sidewinder model (an invented name) with three galvanic cells and no date; a checklist started (Metric), an invented location; notifications allowed from a timed step and "adb shell appops set ${PKG} SCHEDULE_EXACT_ALARM allow" (leave and come back). THE FAULT, ONCE, IN THE PACKAGE BEFORE (so that your timing is proven able to see it): step 26 running, the home key, the application brought to the front 0.7 to 0.9 s before the end: the delay of the post after the end (expected: about 4.5 s late), with the "Removal history" lines. THEN "adb install -r" of the NEW package (quote "Success"): the unit and the run are kept.
4. THE CASE, IN THE NEW PACKAGE, TEN TIMES: step 26 running, the home key, the application brought to the front at 3.0, 2.0, 1.5, 1.0, 0.9, 0.8, 0.7, 0.6, 0.4, 0.2 s before the end (say the offset you got each time): for each: the time of the post against the moment of the end (EXPECTED: within 0.3 s, as an end left alone), whether "dumpsys alarm" shows a cancel and a new alarm of the package at the return (EXPECTED: none), and the signs of the run before (its own group, no SILENT, the keys name it, an ALARM vibration, a player). Any late end: SAY IT FIRST, with its times.
5. WHAT MUST STILL BE SET AGAIN: (a) "Run again" on a running… on an ended timer: a new alarm for the new end, the old one gone ("dumpsys alarm"); (b) a timer running, the application swiped away from the recents (pidof empty), opened again from the launcher 20 s before the end: the end alerts once, on time; (c) a timer running, "adb shell am force-stop ${PKG}" (the alarms of the package are then gone: show it in "dumpsys alarm"), the application opened again 20 s before the end: the alarm is set again and the end alerts on time; (d) the same force-stop, the application opened again 2 s before the end: what happens (on time, late by how much, or shown by the application itself): report it, it is not a fault of this round unless the alert is missing.
6. THE REAL SEQUENCE ONCE MORE, in front: steps 26, 31, 34, each notification left in the shade: each ALERTED (the signs).
7. Stop the instance.

YOUR REPORT (it is saved as a document of the project by the main session, so write it whole in your final answer, in markdown): "Results to read first"; the checkout; points 1 and 2 (the package: path of the copy, size, sha256, signer, permissions); point 3 (the fault seen in the package before: its times; the install over); ONE TABLE for point 4 (the offset, the moment of the end, the time of the post, the delay, a cancel or not, the signs, the verdict: ON TIME, LATE or MISSING); points 5 and 6 with their records and one word each: right, or wrong (what); "WHAT STILL LOOKS WRONG, IN THE ORDER A DIVER WOULD MIND"; what you could not do and why; the instance stopped, with the output of "gmsaas instances list"; "git status --short" of the checkout at the end; "Questions for Arnaud": none expected.

WHAT THE REVIEWER OF THE ROUND SAID (for your information):
${rv.report}

THE REPORT OF THE IMPLEMENTER:
${fix.report}`

const IMPL_SCHEMA = {
  type: 'object',
  properties: {
    worktree: { type: 'string' }, branch: { type: 'string' }, end_commit: { type: 'string', description: 'the SHORT hash (7 characters) of your last commit' },
    check_exit_code: { type: 'integer' },
    stopped: { type: 'boolean', description: 'true ONLY if you stopped before the end on a point that needs the main session' },
    report: { type: 'string', description: 'the whole final report, in markdown' },
  },
  required: ['worktree', 'branch', 'end_commit', 'check_exit_code', 'stopped', 'report'],
}
const REVIEW_SCHEMA = {
  type: 'object',
  properties: {
    verdict: { type: 'string', enum: ['merge', 'do not merge yet'] },
    report: { type: 'string', description: 'the whole report, in markdown' },
  },
  required: ['verdict', 'report'],
}

phase('Round')
const fix = await agent(FIX, { label: 'implementer K15: an alert already pending for the same moment is left alone', phase: 'Round', agentType: 'implementer', isolation: 'worktree', schema: IMPL_SCHEMA })
if (!fix || fix.stopped || fix.check_exit_code !== 0) return { fix, review: null, pkg: null }
phase('Review')
const rv = await agent(REVIEW(fix), { label: 'reviewer: the round K15', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
if (!rv || rv.verdict !== 'merge') return { fix, review: rv, pkg: null }
phase('Package')
const pkg = await agent(PACKAGE(fix, rv), { label: 'device-tester: the package of the round K15, the late case timed', phase: 'Package', agentType: 'device-tester' })
return { fix, review: rv, pkg }
